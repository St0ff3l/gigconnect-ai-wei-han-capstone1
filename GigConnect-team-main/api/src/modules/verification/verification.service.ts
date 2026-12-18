import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { StorageDisk, StorageFileNotFoundError, detectContentType } from '@nestjs/storage';
import { createHash, randomUUID } from 'node:crypto';
import { Prisma, type Document, type VerificationCase } from '../../generated/prisma/client.js';
import {
  AccountType,
  AuditActor,
  ConsentPurpose,
  DocumentKind,
  VerificationReviewer,
  VerificationStatus,
  VerificationType,
} from '../../generated/prisma/enums.js';
import { AuditService } from '../../platform/audit/audit.service.js';
import { apiError } from '../../platform/http/api-error.js';
import { PrismaService } from '../../platform/prisma/prisma.service.js';
import { IdentityDirectoryService, type Account } from '../identity/directory/identity-directory.service.js';
import { ComplianceService } from './compliance.service.js';
import type {
  CreateDocumentUploadDto,
  DocumentUploadDto,
  SubmitSsmDto,
  SubmitVerificationDto,
  VerificationCheckDto,
  VerificationSummaryDto,
} from './dto/verification.dto.js';
import { EkycProvider, type EkycDocument } from './providers/ekyc-provider.js';
import { SsmRegistry } from './providers/ssm-registry.js';
import { VerificationCasesService } from './verification-cases.service.js';
import {
  MAX_AUTOMATIC_TRIES,
  MAX_UNSUBMITTED_UPLOADS_PER_DAY,
  PHOTO_CONTENT_TYPES,
  SIGNED_URL_TTL,
  UNSUBMITTED_UPLOAD_TTL_MS,
} from './verification.constants.js';
import { PHOTO_CHECKED, isOpen, isVerified, itemStates, type ItemState } from './verification.rules.js';

const { STUDENT_ID, IDENTITY, SSM, INTL_COMPLIANCE } = VerificationType;

const EXTENSIONS: Record<string, string> = { 'image/jpeg': '.jpg', 'image/png': '.png', 'application/pdf': '.pdf' };

const isStudent = (type: AccountType) =>
  type === AccountType.LOCAL_STUDENT || type === AccountType.INTERNATIONAL_STUDENT;

function allowedKinds(type: AccountType): DocumentKind[] {
  if (isStudent(type)) return [DocumentKind.STUDENT_ID_CARD, DocumentKind.SELFIE];
  return type === AccountType.BUSINESS_POSTER
    ? [DocumentKind.ID_CARD, DocumentKind.SELFIE, DocumentKind.SSM_CERTIFICATE]
    : [DocumentKind.ID_CARD, DocumentKind.SELFIE];
}

/** FR-03 and FR-04: uploads, submissions and the provider checks behind them. */
@Injectable()
export class VerificationService {
  private readonly logger = new Logger(VerificationService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly disk: StorageDisk,
    private readonly directory: IdentityDirectoryService,
    private readonly cases: VerificationCasesService,
    private readonly compliance: ComplianceService,
    private readonly ekyc: EkycProvider,
    private readonly ssm: SsmRegistry,
    private readonly audit: AuditService,
  ) {}

  async summary(userId: string): Promise<VerificationSummaryDto> {
    const account = await this.directory.getAccount(userId);
    const items = itemStates(account.accountType, await this.cases.listForUser(userId));
    return {
      verified: isVerified(items),
      items: items.map((item) => {
        const rejected = item.status === VerificationStatus.REJECTED;
        return {
          type: item.type,
          isRequired: item.required,
          status: item.status,
          waitingOn: isOpen(item.status) ? (item.latest?.waitingOn ?? null) : null,
          reason: rejected ? (item.latest?.reason ?? null) : null,
          checks: rejected ? ((item.latest?.checks ?? []) as unknown as VerificationCheckDto[]) : [],
          attemptsLeft: item.attemptsLeft,
          canRequestHumanReview: item.canRequestHumanReview,
          validUntil: item.latest?.validUntil?.toISOString() ?? null,
        };
      }),
    };
  }

  /** Step 1 of an upload: the app gets a pre-signed URL and PUTs the file straight to the bucket (ADR-08). */
  async createDocumentUpload(userId: string, dto: CreateDocumentUploadDto): Promise<DocumentUploadDto> {
    const account = await this.directory.getAccount(userId);
    if (!allowedKinds(account.accountType).includes(dto.kind)) {
      throw apiError(HttpStatus.BAD_REQUEST, 'DOCUMENT_KIND_NOT_ALLOWED', 'This document is not needed for your account.');
    }
    if (dto.kind !== DocumentKind.SSM_CERTIFICATE && !PHOTO_CONTENT_TYPES.includes(dto.contentType)) {
      throw apiError(HttpStatus.BAD_REQUEST, 'UNSUPPORTED_FILE_TYPE', 'Upload a JPEG or PNG photo.');
    }
    const now = Date.now();
    const unsubmitted = await this.prisma.document.count({
      where: { userId, createdAt: { gt: new Date(now - UNSUBMITTED_UPLOAD_TTL_MS) }, cases: { none: {} } },
    });
    if (unsubmitted >= MAX_UNSUBMITTED_UPLOADS_PER_DAY) {
      throw apiError(HttpStatus.TOO_MANY_REQUESTS, 'TOO_MANY_UPLOADS', 'Too many uploads today. Try again tomorrow.');
    }

    const id = randomUUID();
    const storageKey = `verification/${userId}/${id}${EXTENSIONS[dto.contentType]}`;
    await this.prisma.document.create({
      data: {
        id,
        userId,
        kind: dto.kind,
        storageKey,
        contentType: dto.contentType,
        sizeBytes: dto.sizeBytes,
        originalName: dto.fileName?.split(/[\\/]/).at(-1)?.slice(0, 120) || null,
        deleteAfter: new Date(now + UNSUBMITTED_UPLOAD_TTL_MS),
      },
    });
    // The URL accepts exactly this type and size, so the limits hold without the file passing through the API.
    const signed = await this.disk.signedUpload(storageKey, {
      contentType: dto.contentType,
      contentLength: dto.sizeBytes,
      expiresIn: SIGNED_URL_TTL,
    });
    // HTTP clients set Content-Length themselves, and browsers refuse to let a page set it.
    const { 'content-length': _length, ...headers } = signed.headers;
    return { documentId: id, uploadUrl: signed.url, headers, expiresAt: signed.expiresAt.toISOString() };
  }

  /** Screens 04 and 19: "Submit for verification". */
  async submit(userId: string, dto: SubmitVerificationDto): Promise<VerificationSummaryDto> {
    const account = await this.directory.getAccount(userId);
    if (!account.emailConfirmed) {
      throw apiError(HttpStatus.FORBIDDEN, 'EMAIL_NOT_CONFIRMED', 'Confirm your email first.');
    }
    const existing = await this.cases.listForUser(userId);
    const due = itemStates(account.accountType, existing).filter(
      (i) => PHOTO_CHECKED.includes(i.type) && i.status !== VerificationStatus.APPROVED,
    );
    this.assertCanSubmit(due);

    const student = isStudent(account.accountType);
    const idDocument = await this.loadDocument(
      userId,
      dto.idDocumentId,
      student ? DocumentKind.STUDENT_ID_CARD : DocumentKind.ID_CARD,
    );
    const selfie = await this.loadDocument(userId, dto.selfieDocumentId, DocumentKind.SELFIE);
    const hashes = new Map([
      [idDocument.id, await this.confirmUpload(idDocument)],
      [selfie.id, await this.confirmUpload(selfie)],
    ]);

    const needsCompliance =
      account.accountType === AccountType.INTERNATIONAL_STUDENT && !existing.some((c) => c.type === INTL_COMPLIANCE);
    const caseIds = await this.openCases(userId, existing, hashes, [
      ...due.map(({ type }) => ({
        type,
        provider: this.ekyc.name,
        documents: type === STUDENT_ID ? [idDocument] : [idDocument, selfie],
      })),
      // Waits here until the two checks above pass; then the international office is asked (FR-05).
      ...(needsCompliance ? [{ type: INTL_COMPLIANCE, documents: [] }] : []),
    ]);
    await this.runChecks(caseIds);
    await this.compliance.startIfReady(userId);
    return this.summary(userId);
  }

  /** Screen 19: the optional SSM number and certificate (leader decision D3, 16 Nov 2026). */
  async submitSsm(userId: string, dto: SubmitSsmDto): Promise<VerificationSummaryDto> {
    const account = await this.directory.getAccount(userId);
    if (account.accountType !== AccountType.BUSINESS_POSTER) {
      throw apiError(HttpStatus.FORBIDDEN, 'SSM_NOT_FOR_ACCOUNT', 'Only business posters can add an SSM number.');
    }
    const existing = await this.cases.listForUser(userId);
    const item = itemStates(account.accountType, existing).find((i) => i.type === SSM)!;
    if (item.status === VerificationStatus.APPROVED) {
      throw apiError(HttpStatus.CONFLICT, 'ALREADY_VERIFIED', 'Your SSM registration is already verified.');
    }
    this.assertCanSubmit([item]);

    const certificate = await this.loadDocument(userId, dto.certificateDocumentId, DocumentKind.SSM_CERTIFICATE);
    const hashes = new Map([[certificate.id, await this.confirmUpload(certificate)]]);
    const caseIds = await this.openCases(
      userId,
      existing,
      hashes,
      [{ type: SSM, provider: this.ssm.name, ssmNumber: dto.ssmNumber, documents: [certificate] }],
      false,
    );
    await this.runChecks(caseIds);
    return this.summary(userId);
  }

  /**
   * After 3 rejected tries the user may ask once for an Admin to look (leader decision D6; admin
   * scope A1). The request is a new case in the admin queue with the files of the last try.
   */
  async requestHumanReview(userId: string, type: VerificationType): Promise<VerificationSummaryDto> {
    const account = await this.directory.getAccount(userId);
    const item = itemStates(account.accountType, await this.cases.listForUser(userId)).find((i) => i.type === type);
    if (!item?.canRequestHumanReview || !item.latest) {
      throw apiError(HttpStatus.CONFLICT, 'HUMAN_REVIEW_NOT_AVAILABLE', 'A human review is not available for this check.');
    }
    const rejected = item.latest;
    try {
      await this.humanReviewCase(userId, type, rejected);
    } catch (e) {
      // Two requests at once: the second hits the unique (user, type, attempt).
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw apiError(HttpStatus.CONFLICT, 'HUMAN_REVIEW_NOT_AVAILABLE', 'A human review is not available for this check.');
      }
      throw e;
    }
    return this.summary(userId);
  }

  private async humanReviewCase(userId: string, type: VerificationType, rejected: VerificationCase): Promise<void> {
    await this.prisma.$transaction(async (tx) => {
      const documents = await tx.verificationCaseDocument.findMany({ where: { caseId: rejected.id } });
      const review = await tx.verificationCase.create({
        data: {
          userId,
          type,
          attempt: rejected.attempt + 1,
          status: VerificationStatus.IN_REVIEW,
          waitingOn: VerificationReviewer.ADMIN,
          humanReviewRequestedAt: new Date(),
          ssmNumber: rejected.ssmNumber,
          documents: { create: documents.map(({ documentId }) => ({ documentId })) },
        },
      });
      // The Admin needs the files: they stay until this case is decided (then BR-14's 30 days start again).
      await tx.document.updateMany({
        where: { deletedAt: null, cases: { some: { caseId: review.id } } },
        data: { deleteAfter: null },
      });
      await this.audit.record(tx, {
        actorType: AuditActor.USER,
        actorId: userId,
        action: 'VERIFICATION_HUMAN_REVIEW_REQUESTED',
        targetType: 'VerificationCase',
        targetId: review.id,
        data: { type, after: rejected.id },
      });
    });
  }

  /**
   * Sends PENDING cases to their provider and applies the result. A provider failure leaves
   * the case PENDING; the maintenance run calls this again.
   */
  async runChecks(caseIds: string[]): Promise<void> {
    for (const id of caseIds) {
      const found = await this.prisma.verificationCase.findUnique({
        where: { id },
        include: { documents: { include: { document: true } } },
      });
      if (found?.status !== VerificationStatus.PENDING || found.waitingOn !== VerificationReviewer.PROVIDER) continue;
      try {
        const account = await this.directory.getAccount(found.userId);
        const result = await this.check(found, account, found.documents.map((d) => d.document));
        await this.cases.decide(
          id,
          { outcome: result.outcome, reason: result.reason, checks: result.checks, providerReference: result.reference },
          { type: AuditActor.PROVIDER },
        );
      } catch (e) {
        this.logger.error(`Provider check failed for case ${id}: ${String(e)}`);
      }
    }
  }

  private async check(found: VerificationCase, account: Account, documents: Document[]) {
    const subject = { fullName: account.fullName, universityName: account.university?.name };
    const document = (...kinds: DocumentKind[]): EkycDocument => {
      const match = documents.find((d) => kinds.includes(d.kind));
      if (!match) throw new Error(`Case ${found.id} has no ${kinds.join(' or ')} document`);
      return match;
    };
    switch (found.type) {
      case STUDENT_ID:
        return this.ekyc.checkStudentId(subject, document(DocumentKind.STUDENT_ID_CARD));
      case IDENTITY:
        return this.ekyc.checkIdentity(
          subject,
          document(DocumentKind.STUDENT_ID_CARD, DocumentKind.ID_CARD),
          document(DocumentKind.SELFIE),
        );
      case SSM: {
        const result = await this.ssm.lookUp({ ssmNumber: found.ssmNumber!, businessName: account.businessName });
        return { ...result, checks: undefined };
      }
      default:
        throw new Error(`No provider checks ${found.type} cases`);
    }
  }

  private assertCanSubmit(due: ItemState[]): void {
    if (due.length === 0) {
      throw apiError(HttpStatus.CONFLICT, 'ALREADY_VERIFIED', 'You are already verified.');
    }
    if (due.some((i) => isOpen(i.status))) {
      throw apiError(HttpStatus.CONFLICT, 'VERIFICATION_IN_PROGRESS', 'We are still checking your last upload.');
    }
    if (due.some((i) => i.attemptsLeft === 0)) {
      throw apiError(
        HttpStatus.CONFLICT,
        'NO_TRIES_LEFT',
        `You have used all ${MAX_AUTOMATIC_TRIES} tries. You can ask for a human review.`,
      );
    }
  }

  private async loadDocument(userId: string, id: string, kind: DocumentKind): Promise<Document> {
    const document = await this.prisma.document.findFirst({
      where: { id, userId, kind, deletedAt: null, cases: { none: {} } },
    });
    if (!document) {
      throw apiError(HttpStatus.BAD_REQUEST, 'DOCUMENT_NOT_FOUND', 'We could not find that upload. Upload the file again.');
    }
    return document;
  }

  /** Checks the file really is in the bucket and is what the app said it was; returns its SHA-256. */
  private async confirmUpload(document: Document): Promise<string> {
    let bytes: Buffer;
    try {
      bytes = await this.disk.getBuffer(document.storageKey);
    } catch (e) {
      if (!(e instanceof StorageFileNotFoundError)) throw e;
      throw apiError(HttpStatus.BAD_REQUEST, 'DOCUMENT_NOT_UPLOADED', 'A file did not finish uploading. Upload it again.');
    }
    // The declared type is the client's claim; the first bytes show what the file is.
    if (bytes.length !== document.sizeBytes || detectContentType(bytes.subarray(0, 16)) !== document.contentType) {
      await this.disk.delete(document.storageKey);
      throw apiError(HttpStatus.BAD_REQUEST, 'DOCUMENT_UNREADABLE', 'That file could not be read. Upload it again.');
    }
    return createHash('sha256').update(bytes).digest('hex');
  }

  private async openCases(
    userId: string,
    existing: VerificationCase[],
    hashes: Map<string, string>,
    cases: { type: VerificationType; provider?: string; ssmNumber?: string; documents: Document[] }[],
    biometricConsent = true,
  ): Promise<string[]> {
    const nextAttempt = (type: VerificationType) =>
      Math.max(0, ...existing.filter((c) => c.type === type).map((c) => c.attempt)) + 1;
    try {
      return await this.prisma.$transaction(async (tx) => {
        if (biometricConsent) {
          await this.directory.recordConsent(tx, userId, ConsentPurpose.BIOMETRIC_VERIFICATION);
        }
        // A submitted file is kept until BR-14's 30 days after the decision, not the 24 h of a stray upload.
        for (const id of new Set(cases.flatMap((c) => c.documents.map((d) => d.id)))) {
          await tx.document.update({ where: { id }, data: { sha256: hashes.get(id), deleteAfter: null } });
        }
        const ids: string[] = [];
        for (const { type, provider, ssmNumber, documents } of cases) {
          const created = await tx.verificationCase.create({
            data: {
              userId,
              type,
              attempt: nextAttempt(type),
              waitingOn: provider ? VerificationReviewer.PROVIDER : null,
              provider,
              ssmNumber,
              documents: { create: documents.map((d) => ({ documentId: d.id })) },
            },
          });
          await this.audit.record(tx, {
            actorType: AuditActor.USER,
            actorId: userId,
            action: 'VERIFICATION_SUBMITTED',
            targetType: 'VerificationCase',
            targetId: created.id,
            data: { type, attempt: created.attempt },
          });
          ids.push(created.id);
        }
        return ids;
      });
    } catch (e) {
      // Two submissions at once: the second hits the unique (user, type, attempt).
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw apiError(HttpStatus.CONFLICT, 'VERIFICATION_IN_PROGRESS', 'We are still checking your last upload.');
      }
      throw e;
    }
  }
}
