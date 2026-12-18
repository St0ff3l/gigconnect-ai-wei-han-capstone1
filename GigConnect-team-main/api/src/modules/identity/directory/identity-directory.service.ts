import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Prisma } from '../../../generated/prisma/client.js';
import type { AccountType, ConsentPurpose } from '../../../generated/prisma/enums.js';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';

/** What other modules may know about an account. */
export interface Account {
  id: string;
  fullName: string;
  email: string;
  accountType: AccountType;
  /** False for a student who has not confirmed the university email yet (FR-02). */
  emailConfirmed: boolean;
  /** Students only. */
  university: { name: string; internationalOfficeEmail: string | null } | null;
  /** Posters only. */
  businessName: string | null;
}

/** M1's interface for other modules (register §3): they call this, never M1's tables. */
@Injectable()
export class IdentityDirectoryService {
  private readonly policyVersion: string;

  constructor(
    private readonly prisma: PrismaService,
    config: ConfigService,
  ) {
    this.policyVersion = config.getOrThrow<string>('POLICY_VERSION');
  }

  async getAccount(userId: string): Promise<Account> {
    const user = await this.prisma.user.findUniqueOrThrow({
      where: { id: userId },
      include: { studentProfile: { include: { university: true } }, posterProfile: true },
    });
    const university = user.studentProfile?.university;
    return {
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      accountType: user.accountType,
      emailConfirmed: !user.studentProfile || user.emailVerifiedAt !== null,
      university: university
        ? { name: university.name, internationalOfficeEmail: university.internationalOfficeEmail }
        : null,
      businessName: user.posterProfile?.businessName ?? null,
    };
  }

  /**
   * Business names of these posters, for the job list (browse-jobs minutes D14). An
   * individual poster is left out: no private person is named before acceptance.
   */
  async businessNames(userIds: string[]): Promise<Map<string, string>> {
    if (!userIds.length) return new Map();
    const rows = await this.prisma.posterProfile.findMany({
      where: { userId: { in: userIds }, businessName: { not: null }, user: { accountType: 'BUSINESS_POSTER' } },
      select: { userId: true, businessName: true },
    });
    return new Map(rows.map((r) => [r.userId, r.businessName!]));
  }

  /** The name was matched against an ID (M2): from now on the user cannot edit it (FR-06). */
  async lockFullName(tx: Prisma.TransactionClient, userId: string): Promise<void> {
    await tx.user.updateMany({ where: { id: userId, fullNameLockedAt: null }, data: { fullNameLockedAt: new Date() } });
  }

  /** Records a PDPA consent (NFR-06) inside the caller's transaction. */
  async recordConsent(tx: Prisma.TransactionClient, userId: string, purpose: ConsentPurpose): Promise<void> {
    await tx.consentRecord.create({ data: { userId, purpose, policyVersion: this.policyVersion } });
  }
}
