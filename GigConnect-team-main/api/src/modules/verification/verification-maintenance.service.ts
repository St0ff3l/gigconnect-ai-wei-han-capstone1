import { Inject, Injectable, Logger, OnApplicationBootstrap, OnModuleDestroy } from '@nestjs/common';
import { StorageDisk } from '@nestjs/storage';
import { Redis } from 'ioredis';
import { AuditActor, VerificationReviewer, VerificationStatus, VerificationType } from '../../generated/prisma/enums.js';
import { AuditService } from '../../platform/audit/audit.service.js';
import { PrismaService } from '../../platform/prisma/prisma.service.js';
import { REDIS } from '../../platform/redis/redis.module.js';
import { ComplianceService } from './compliance.service.js';
import { VerificationService } from './verification.service.js';

const RUN_EVERY_MS = 10 * 60 * 1000;
const FIRST_RUN_AFTER_MS = 30 * 1000;
/** A provider check that is still PENDING after this long is sent again. */
const RETRY_PENDING_AFTER_MS = 2 * 60 * 1000;
const LOCK_KEY = 'verification:maintenance:lock';

export interface MaintenanceResult {
  retried: number;
  linksExpired: number;
  casesExpired: number;
  filesDeleted: number;
}

/**
 * The timed work of M2 (register §2, Scheduler): retries, expiry (D6) and deleting ID images
 * (BR-14). It reads what is due from the database, so nothing is lost across restarts. It runs
 * on a timer here; it moves onto BullMQ with the other timers when that is built (ADR-06).
 */
@Injectable()
export class VerificationMaintenanceService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(VerificationMaintenanceService.name);
  private timers: NodeJS.Timeout[] = [];

  constructor(
    private readonly prisma: PrismaService,
    private readonly disk: StorageDisk,
    private readonly verification: VerificationService,
    private readonly compliance: ComplianceService,
    private readonly audit: AuditService,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  onApplicationBootstrap(): void {
    // Tests call run() themselves.
    if (process.env.NODE_ENV === 'test') return;
    const tick = () => void this.runOnOneInstance().catch((e) => this.logger.error(`Maintenance failed: ${String(e)}`));
    this.timers = [setTimeout(tick, FIRST_RUN_AFTER_MS), setInterval(tick, RUN_EVERY_MS)];
    for (const timer of this.timers) timer.unref();
  }

  onModuleDestroy(): void {
    for (const timer of this.timers) clearTimeout(timer);
  }

  /** With two API instances (NFR-02), only the one that takes the lock runs. */
  private async runOnOneInstance(): Promise<void> {
    if (!(await this.redis.set(LOCK_KEY, '1', 'PX', RUN_EVERY_MS / 2, 'NX'))) return;
    const result = await this.run();
    if (Object.values(result).some((n) => n > 0)) this.logger.log(`Maintenance: ${JSON.stringify(result)}`);
  }

  async run(now = new Date()): Promise<MaintenanceResult> {
    const stuck = await this.prisma.verificationCase.findMany({
      where: {
        status: VerificationStatus.PENDING,
        waitingOn: VerificationReviewer.PROVIDER,
        updatedAt: { lt: new Date(now.getTime() - RETRY_PENDING_AFTER_MS) },
      },
      select: { id: true },
    });
    await this.verification.runChecks(stuck.map((c) => c.id));

    const awaitingOffice = await this.prisma.verificationCase.findMany({
      where: { type: VerificationType.INTL_COMPLIANCE, status: VerificationStatus.PENDING },
      select: { userId: true },
    });
    for (const { userId } of awaitingOffice) await this.compliance.startIfReady(userId);

    return {
      retried: stuck.length,
      linksExpired: await this.compliance.expireLinks(),
      casesExpired: await this.expireCases(now),
      filesDeleted: await this.deleteDueFiles(now),
    };
  }

  /** An approval past its validity (a student ID after 12 months) becomes EXPIRED. */
  private async expireCases(now: Date): Promise<number> {
    const due = await this.prisma.verificationCase.findMany({
      where: { status: VerificationStatus.APPROVED, validUntil: { lt: now } },
      select: { id: true },
    });
    for (const { id } of due) {
      await this.prisma.$transaction(async (tx) => {
        const { count } = await tx.verificationCase.updateMany({
          where: { id, status: VerificationStatus.APPROVED },
          data: { status: VerificationStatus.EXPIRED },
        });
        if (count === 0) return;
        await this.audit.record(tx, {
          actorType: AuditActor.SYSTEM,
          action: 'VERIFICATION_EXPIRED',
          targetType: 'VerificationCase',
          targetId: id,
        });
      });
    }
    return due.length;
  }

  /** BR-14: removes the file from the bucket; the row keeps the hash and the decision. */
  private async deleteDueFiles(now: Date): Promise<number> {
    const due = await this.prisma.document.findMany({
      where: { deletedAt: null, deleteAfter: { lt: now } },
      select: { id: true, storageKey: true },
      take: 500,
    });
    for (const { id, storageKey } of due) {
      await this.disk.delete(storageKey);
      await this.prisma.document.update({ where: { id }, data: { deletedAt: now, originalName: null } });
    }
    return due.length;
  }
}
