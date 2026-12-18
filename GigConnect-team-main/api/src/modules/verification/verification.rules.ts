import { AccountType, VerificationStatus, VerificationType } from '../../generated/prisma/enums.js';
import { MAX_AUTOMATIC_TRIES } from './verification.constants.js';

/** What the rules need to know about a case. */
export interface CaseFacts {
  type: VerificationType;
  status: VerificationStatus;
  attempt: number;
  humanReviewRequestedAt: Date | null;
}

export type ItemStatus = VerificationStatus | 'NOT_STARTED';

export interface ItemState<C extends CaseFacts = CaseFacts> {
  type: VerificationType;
  /** False for SSM: it only adds a badge (leader decision D3, 16 Nov 2026). */
  required: boolean;
  status: ItemStatus;
  latest: C | null;
  attemptsLeft: number;
  canRequestHumanReview: boolean;
}

const { STUDENT_ID, IDENTITY, SSM, INTL_COMPLIANCE } = VerificationType;

/** BR-01 for students and BR-02 for posters. */
const REQUIRED: Record<AccountType, VerificationType[]> = {
  LOCAL_STUDENT: [STUDENT_ID, IDENTITY],
  INTERNATIONAL_STUDENT: [STUDENT_ID, IDENTITY, INTL_COMPLIANCE],
  INDIVIDUAL_POSTER: [IDENTITY],
  BUSINESS_POSTER: [IDENTITY],
};

const OPTIONAL: Partial<Record<AccountType, VerificationType[]>> = {
  BUSINESS_POSTER: [SSM],
};

/** The types a provider checks from uploaded photos (the others have no "try again"). */
export const PHOTO_CHECKED: VerificationType[] = [STUDENT_ID, IDENTITY];

const OPEN: VerificationStatus[] = [VerificationStatus.PENDING, VerificationStatus.IN_REVIEW];

export const isOpen = (status: ItemStatus): boolean => OPEN.includes(status as VerificationStatus);

function itemState<C extends CaseFacts>(type: VerificationType, required: boolean, cases: C[]): ItemState<C> {
  const ofType = cases.filter((c) => c.type === type).sort((a, b) => a.attempt - b.attempt);
  const latest = ofType.at(-1) ?? null;
  // Tries count from the last approval: a user whose approval expired starts again with 3.
  const lastGood = ofType.findLastIndex(
    (c) => c.status === VerificationStatus.APPROVED || c.status === VerificationStatus.EXPIRED,
  );
  const run = ofType.slice(lastGood + 1);
  const tries = run.length;
  // The international office is asked once; after that only an Admin can look again.
  const attemptsLeft = type === INTL_COMPLIANCE ? 0 : Math.max(MAX_AUTOMATIC_TRIES - tries, 0);
  return {
    type,
    required,
    status: latest?.status ?? 'NOT_STARTED',
    latest,
    attemptsLeft,
    canRequestHumanReview:
      latest?.status === VerificationStatus.REJECTED &&
      attemptsLeft === 0 &&
      run.every((c) => c.humanReviewRequestedAt === null),
  };
}

/** One item per check that applies to the account type, in the order the screens show them. */
export function itemStates<C extends CaseFacts>(accountType: AccountType, cases: C[]): ItemState<C>[] {
  return [
    ...REQUIRED[accountType].map((type) => itemState(type, true, cases)),
    ...(OPTIONAL[accountType] ?? []).map((type) => itemState(type, false, cases)),
  ];
}

/** BR-01: the student may apply. BR-02: the poster may publish. */
export const isVerified = (items: ItemState[]): boolean =>
  items.filter((i) => i.required).every((i) => i.status === VerificationStatus.APPROVED);
