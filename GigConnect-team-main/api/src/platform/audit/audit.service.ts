import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import type { AuditActor } from '../../generated/prisma/enums.js';

export interface AuditEntry {
  actorType: AuditActor;
  /** The user or admin who acted; omit for PROVIDER, UNIVERSITY and SYSTEM. */
  actorId?: string;
  action: string;
  targetType: string;
  targetId: string;
  reason?: string;
  data?: Prisma.InputJsonObject;
}

/** Writes the append-only audit log (NFR-12). */
@Injectable()
export class AuditService {
  /** Takes the caller's transaction, so the entry commits or rolls back with the change it records. */
  async record(tx: Prisma.TransactionClient, entry: AuditEntry): Promise<void> {
    await tx.auditLog.create({ data: entry });
  }
}
