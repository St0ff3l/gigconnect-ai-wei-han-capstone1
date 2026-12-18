import { Injectable } from '@nestjs/common';
import type { Prisma, VerificationCase } from '../../generated/prisma/client.js';
import { AuditActor, VerificationReviewer, VerificationStatus, VerificationType } from '../../generated/prisma/enums.js';
import { AuditService } from '../../platform/audit/audit.service.js';
import { PrismaService } from '../../platform/prisma/prisma.service.js';
import { IdentityDirectoryService } from '../identity/directory/identity-directory.service.js';
import type { ProviderOutcome, VerificationCheck } from './providers/ekyc-provider.js';
import { DOCUMENT_RETENTION_MS, STUDENT_ID_VALID_MONTHS } from './verification.constants.js';

export interface CaseDecision {
  /** UNCLEAR is not a decision: the case goes to the admin queue (ADR-14). */
  outcome: ProviderOutcome;
  reason?: string;
  checks?: VerificationCheck[];
  providerReference?: string;
}

export interface Actor {
  type: AuditActor;
  id?: string;
}

const DECIDED = [VerificationStatus.APPROVED, VerificationStatus.REJECTED, VerificationStatus.EXPIRED];

/** The state changes of a VerificationCase (register §5). Each one is audited (NFR-12). */
@Injectable()
export class VerificationCasesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
    private readonly directory: IdentityDirectoryService,
  ) {}

  /** Users among `userIds` with an APPROVED case of this type. */
  async approvedAmong(type: VerificationType, userIds: string[]): Promise<Set<string>> {
    if (!userIds.length) return new Set();
    const rows = await this.prisma.verificationCase.findMany({
      where: { type, status: VerificationStatus.APPROVED, userId: { in: userIds } },
      select: { userId: true },
      distinct: ['userId'],
    });
    return new Set(rows.map((r) => r.userId));
  }

  /** Every user with an APPROVED case of this type. */
  async approvedUserIds(type: VerificationType): Promise<string[]> {
    const rows = await this.prisma.verificationCase.findMany({
      where: { type, status: VerificationStatus.APPROVED },
      select: { userId: true },
      distinct: ['userId'],
    });
    return rows.map((r) => r.userId);
  }

  listForUser(userId: string): Promise<VerificationCase[]> {
    return this.prisma.verificationCase.findMany({ where: { userId }, orderBy: { attempt: 'asc' } });
  }

  /**
   * Applies a provider, university or admin result to an open case. Returns null when the
   * case was already decided (a repeated webhook, or two reviewers at once).
   */
  async decide(caseId: string, decision: CaseDecision, actor: Actor): Promise<VerificationCase | null> {
    return this.prisma.$transaction(async (tx) => {
      const now = new Date();
      const open = { id: caseId, status: { in: [VerificationStatus.PENDING, VerificationStatus.IN_REVIEW] } };
      const current = await tx.verificationCase.findFirst({ where: open });
      if (!current) return null;

      const data: Prisma.VerificationCaseUpdateManyMutationInput =
        decision.outcome === 'UNCLEAR'
          ? { status: VerificationStatus.IN_REVIEW, waitingOn: VerificationReviewer.ADMIN }
          : {
              status: decision.outcome,
              waitingOn: null,
              decidedAt: now,
              reason: decision.outcome === 'REJECTED' ? (decision.reason ?? null) : null,
              validUntil:
                decision.outcome === 'APPROVED' && current.type === VerificationType.STUDENT_ID
                  ? addMonths(now, STUDENT_ID_VALID_MONTHS)
                  : null,
            };
      // The one-time compliance link stops working with any result.
      const { count } = await tx.verificationCase.updateMany({
        where: open,
        data: {
          ...data,
          linkTokenHash: null,
          linkExpiresAt: null,
          ...(decision.checks ? { checks: decision.checks as unknown as Prisma.InputJsonValue } : {}),
          ...(decision.providerReference ? { providerReference: decision.providerReference } : {}),
        },
      });
      if (count === 0) return null;

      await this.audit.record(tx, {
        actorType: actor.type,
        actorId: actor.id,
        action: decision.outcome === 'UNCLEAR' ? 'VERIFICATION_SENT_TO_ADMIN' : `VERIFICATION_${decision.outcome}`,
        targetType: 'VerificationCase',
        targetId: caseId,
        reason: decision.reason,
        data: { type: current.type, from: current.status },
      });
      if (decision.outcome !== 'UNCLEAR') await this.scheduleDocumentDeletion(tx, caseId, now);
      if (decision.outcome === 'APPROVED' && current.type === VerificationType.IDENTITY) {
        await this.directory.lockFullName(tx, current.userId);
      }
      return tx.verificationCase.findUniqueOrThrow({ where: { id: caseId } });
    });
  }

  /** Hands an open case to an Admin without deciding it. */
  async sendToAdmin(tx: Prisma.TransactionClient, caseId: string, actor: Actor, reason: string): Promise<boolean> {
    const { count } = await tx.verificationCase.updateMany({
      where: {
        id: caseId,
        OR: [
          { status: VerificationStatus.PENDING },
          { status: VerificationStatus.IN_REVIEW, waitingOn: { not: VerificationReviewer.ADMIN } },
        ],
      },
      data: {
        status: VerificationStatus.IN_REVIEW,
        waitingOn: VerificationReviewer.ADMIN,
        linkTokenHash: null,
        linkExpiresAt: null,
      },
    });
    if (count === 0) return false;
    await this.audit.record(tx, {
      actorType: actor.type,
      actorId: actor.id,
      action: 'VERIFICATION_SENT_TO_ADMIN',
      targetType: 'VerificationCase',
      targetId: caseId,
      reason,
    });
    return true;
  }

  /** BR-14: a file goes 30 days after the last decision among the cases that used it. */
  private async scheduleDocumentDeletion(tx: Prisma.TransactionClient, caseId: string, now: Date): Promise<void> {
    await tx.document.updateMany({
      where: {
        deletedAt: null,
        cases: { some: { caseId }, every: { case: { status: { in: DECIDED } } } },
      },
      data: { deleteAfter: new Date(now.getTime() + DOCUMENT_RETENTION_MS) },
    });
  }
}

function addMonths(date: Date, months: number): Date {
  const result = new Date(date);
  result.setUTCMonth(result.getUTCMonth() + months);
  return result;
}
