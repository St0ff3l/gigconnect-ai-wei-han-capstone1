import { Injectable } from '@nestjs/common';
import { VerificationStatus, VerificationType } from '../../generated/prisma/enums.js';
import { IdentityDirectoryService } from '../identity/directory/identity-directory.service.js';
import { VerificationCasesService } from './verification-cases.service.js';
import { isVerified, itemStates } from './verification.rules.js';

export interface VerificationBadges {
  /** Students: may apply (BR-01). Posters: may publish (BR-02). */
  verified: boolean;
  /** The "SSM verified" badge (screens 08, 20, 29). */
  ssmVerified: boolean;
}

/** M2's interface for other modules (register §3): they ask here, never M2's tables. */
@Injectable()
export class VerificationStatusService {
  constructor(
    private readonly directory: IdentityDirectoryService,
    private readonly cases: VerificationCasesService,
  ) {}

  /** Which of these posters have the "SSM verified" badge, for the job list and detail (FR-09). */
  ssmVerifiedAmong(userIds: string[]): Promise<Set<string>> {
    return this.cases.approvedAmong(VerificationType.SSM, userIds);
  }

  /** Every poster with the "SSM verified" badge: the "SSM verified only" filter (browse-jobs minutes D6). */
  ssmVerifiedUserIds(): Promise<string[]> {
    return this.cases.approvedUserIds(VerificationType.SSM);
  }

  async badges(userId: string): Promise<VerificationBadges> {
    const account = await this.directory.getAccount(userId);
    const items = itemStates(account.accountType, await this.cases.listForUser(userId));
    return {
      verified: isVerified(items),
      ssmVerified: items.some((i) => i.type === VerificationType.SSM && i.status === VerificationStatus.APPROVED),
    };
  }
}
