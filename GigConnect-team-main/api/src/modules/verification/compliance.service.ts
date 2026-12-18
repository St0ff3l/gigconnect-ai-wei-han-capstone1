import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHash, randomBytes } from 'node:crypto';
import type { VerificationCase } from '../../generated/prisma/client.js';
import { AuditActor, VerificationReviewer, VerificationStatus, VerificationType } from '../../generated/prisma/enums.js';
import { apiError } from '../../platform/http/api-error.js';
import { Mailer } from '../../platform/mail/mailer.js';
import { PrismaService } from '../../platform/prisma/prisma.service.js';
import { IdentityDirectoryService, type Account } from '../identity/directory/identity-directory.service.js';
import type { ComplianceDecision, ComplianceRequestDto } from './dto/verification.dto.js';
import { VerificationCasesService } from './verification-cases.service.js';
import { COMPLIANCE_LINK_TTL_MS } from './verification.constants.js';

const { STUDENT_ID, IDENTITY, INTL_COMPLIANCE } = VerificationType;

const hashToken = (token: string) => createHash('sha256').update(token).digest('hex');

/**
 * FR-05: the University International Office confirms an international student through an
 * emailed one-time link (leader decision D5, 16 Nov 2026). The platform records the answer
 * only; it holds no work-eligibility rules (register §2).
 */
@Injectable()
export class ComplianceService {
  private readonly logger = new Logger(ComplianceService.name);
  private readonly appWebUrl: string;

  constructor(
    private readonly prisma: PrismaService,
    private readonly cases: VerificationCasesService,
    private readonly directory: IdentityDirectoryService,
    private readonly mailer: Mailer,
    config: ConfigService,
  ) {
    this.appWebUrl = config.getOrThrow<string>('APP_WEB_URL').replace(/\/$/, '');
  }

  /**
   * Emails the office once the student ID and identity are approved. With no office email on
   * file the case waits for an Admin. Safe to call again: only a PENDING case is picked up.
   */
  async startIfReady(userId: string): Promise<void> {
    const latest = new Map<VerificationType, VerificationCase>();
    for (const c of await this.cases.listForUser(userId)) latest.set(c.type, c);
    const pending = latest.get(INTL_COMPLIANCE);
    if (pending?.status !== VerificationStatus.PENDING) return;
    const approved = (type: VerificationType) => latest.get(type)?.status === VerificationStatus.APPROVED;
    if (!approved(STUDENT_ID) || !approved(IDENTITY)) return;

    const account = await this.directory.getAccount(userId);
    const officeEmail = account.university?.internationalOfficeEmail;
    if (!officeEmail) {
      await this.prisma.$transaction((tx) =>
        this.cases.sendToAdmin(tx, pending.id, { type: AuditActor.SYSTEM }, 'No international office email on file'),
      );
      return;
    }

    const token = randomBytes(32).toString('base64url');
    const expiresAt = new Date(Date.now() + COMPLIANCE_LINK_TTL_MS);
    // Claim the case first, so two API instances cannot both send a link.
    const { count } = await this.prisma.verificationCase.updateMany({
      where: { id: pending.id, status: VerificationStatus.PENDING },
      data: {
        status: VerificationStatus.IN_REVIEW,
        waitingOn: VerificationReviewer.UNIVERSITY,
        linkTokenHash: hashToken(token),
        linkExpiresAt: expiresAt,
      },
    });
    if (count === 0) return;
    try {
      await this.mailer.send({ to: officeEmail, ...this.message(account, token, expiresAt) });
    } catch (e) {
      // Back to PENDING: the maintenance run tries again.
      this.logger.error(`Could not email the international office for case ${pending.id}: ${String(e)}`);
      await this.prisma.verificationCase.updateMany({
        where: { id: pending.id, status: VerificationStatus.IN_REVIEW, waitingOn: VerificationReviewer.UNIVERSITY },
        data: { status: VerificationStatus.PENDING, waitingOn: null, linkTokenHash: null, linkExpiresAt: null },
      });
    }
  }

  /** What the office sees when it opens the link. */
  async lookUp(token: string): Promise<ComplianceRequestDto> {
    const found = await this.findByToken(token);
    const account = await this.directory.getAccount(found.userId);
    return {
      studentName: account.fullName,
      studentEmail: account.email,
      universityName: account.university?.name ?? '',
      expiresAt: found.linkExpiresAt!.toISOString(),
    };
  }

  async decide(token: string, decision: ComplianceDecision): Promise<void> {
    const found = await this.findByToken(token);
    const decided = await this.cases.decide(
      found.id,
      decision === 'CONFIRM'
        ? { outcome: 'APPROVED' }
        : {
            outcome: 'REJECTED',
            reason: "Your university's international office could not confirm your eligibility.",
          },
      { type: AuditActor.UNIVERSITY },
    );
    if (!decided) throw this.invalidLink();
  }

  /** A link nobody answered in 14 days: the case moves to the admin queue. */
  async expireLinks(): Promise<number> {
    const expired = await this.prisma.verificationCase.findMany({
      where: {
        status: VerificationStatus.IN_REVIEW,
        waitingOn: VerificationReviewer.UNIVERSITY,
        linkExpiresAt: { lt: new Date() },
      },
      select: { id: true },
    });
    for (const { id } of expired) {
      await this.prisma.$transaction((tx) =>
        this.cases.sendToAdmin(tx, id, { type: AuditActor.SYSTEM }, 'The international office did not answer in time'),
      );
    }
    return expired.length;
  }

  private async findByToken(token: string): Promise<VerificationCase> {
    const found = await this.prisma.verificationCase.findFirst({
      where: {
        linkTokenHash: hashToken(token),
        type: INTL_COMPLIANCE,
        status: VerificationStatus.IN_REVIEW,
        waitingOn: VerificationReviewer.UNIVERSITY,
        linkExpiresAt: { gt: new Date() },
      },
    });
    if (!found) throw this.invalidLink();
    return found;
  }

  private invalidLink() {
    return apiError(HttpStatus.NOT_FOUND, 'COMPLIANCE_LINK_INVALID', 'This link has expired or was already used.');
  }

  private message(account: Account, token: string, expiresAt: Date) {
    // The token sits after the "#", so browsers do not send it to the server that hosts the app.
    const link = `${this.appWebUrl}/#/compliance?token=${token}`;
    const until = expiresAt.toLocaleDateString('en-GB', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
      timeZone: 'Asia/Kuala_Lumpur',
    });
    return {
      subject: `GigConnect: please confirm a student's eligibility (${account.fullName})`,
      text: [
        'Hello,',
        '',
        `${account.fullName} (${account.email}) signed up to GigConnect as an international student at ${account.university?.name}. GigConnect is a platform where university students in Malaysia find part-time jobs.`,
        '',
        'Before this student can apply for jobs, we ask the international office to confirm that the student is eligible. Open this link and choose "Confirm" or "Cannot confirm":',
        '',
        link,
        '',
        `The link works once and expires on ${until}. If you did not expect this email, you can ignore it.`,
        '',
        'GigConnect',
      ].join('\n'),
    };
  }
}
