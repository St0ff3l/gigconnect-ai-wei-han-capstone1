import { AccountType, VerificationStatus, VerificationType } from '../../generated/prisma/enums.js';
import { isVerified, itemStates, type CaseFacts } from './verification.rules.js';

const { STUDENT_ID, IDENTITY, SSM, INTL_COMPLIANCE } = VerificationType;
const { PENDING, IN_REVIEW, APPROVED, REJECTED, EXPIRED } = VerificationStatus;

const aCase = (
  type: VerificationType,
  attempt: number,
  status: VerificationStatus,
  humanReviewRequestedAt: Date | null = null,
): CaseFacts => ({ type, attempt, status, humanReviewRequestedAt });

const item = (accountType: AccountType, cases: CaseFacts[], type: VerificationType) =>
  itemStates(accountType, cases).find((i) => i.type === type)!;

describe('verification rules', () => {
  it('lists the checks each account type needs (BR-01, BR-02)', () => {
    const types = (accountType: AccountType) => itemStates(accountType, []).map((i) => [i.type, i.required]);
    expect(types(AccountType.LOCAL_STUDENT)).toEqual([[STUDENT_ID, true], [IDENTITY, true]]);
    expect(types(AccountType.INTERNATIONAL_STUDENT)).toEqual([
      [STUDENT_ID, true],
      [IDENTITY, true],
      [INTL_COMPLIANCE, true],
    ]);
    expect(types(AccountType.INDIVIDUAL_POSTER)).toEqual([[IDENTITY, true]]);
    // SSM is optional: it adds a badge only (leader decision D3).
    expect(types(AccountType.BUSINESS_POSTER)).toEqual([[IDENTITY, true], [SSM, false]]);
  });

  it('starts with 3 tries and nothing verified', () => {
    const items = itemStates(AccountType.LOCAL_STUDENT, []);
    expect(items.map((i) => [i.status, i.attemptsLeft])).toEqual([['NOT_STARTED', 3], ['NOT_STARTED', 3]]);
    expect(isVerified(items)).toBe(false);
  });

  it('verifies a local student once the student ID and identity are approved', () => {
    const cases = [aCase(STUDENT_ID, 1, APPROVED), aCase(IDENTITY, 1, REJECTED), aCase(IDENTITY, 2, APPROVED)];
    expect(isVerified(itemStates(AccountType.LOCAL_STUDENT, cases))).toBe(true);
    // The same cases do not verify an international student: compliance is missing.
    expect(isVerified(itemStates(AccountType.INTERNATIONAL_STUDENT, cases))).toBe(false);
  });

  it('verifies a business poster without SSM', () => {
    expect(isVerified(itemStates(AccountType.BUSINESS_POSTER, [aCase(IDENTITY, 1, APPROVED)]))).toBe(true);
  });

  it('counts a try for each rejected or open case', () => {
    expect(item(AccountType.LOCAL_STUDENT, [aCase(IDENTITY, 1, REJECTED)], IDENTITY).attemptsLeft).toBe(2);
    expect(
      item(AccountType.LOCAL_STUDENT, [aCase(IDENTITY, 1, REJECTED), aCase(IDENTITY, 2, PENDING)], IDENTITY).attemptsLeft,
    ).toBe(1);
  });

  it('offers one human review after the third rejection', () => {
    const two = [aCase(IDENTITY, 1, REJECTED), aCase(IDENTITY, 2, REJECTED)];
    expect(item(AccountType.INDIVIDUAL_POSTER, two, IDENTITY).canRequestHumanReview).toBe(false);

    const three = [...two, aCase(IDENTITY, 3, REJECTED)];
    expect(item(AccountType.INDIVIDUAL_POSTER, three, IDENTITY)).toMatchObject({
      attemptsLeft: 0,
      canRequestHumanReview: true,
    });

    const inReview = [...two, aCase(IDENTITY, 3, IN_REVIEW, new Date())];
    expect(item(AccountType.INDIVIDUAL_POSTER, inReview, IDENTITY).canRequestHumanReview).toBe(false);

    // The Admin rejected it too: the one human review is used.
    const final = [...two, aCase(IDENTITY, 3, REJECTED, new Date())];
    expect(item(AccountType.INDIVIDUAL_POSTER, final, IDENTITY).canRequestHumanReview).toBe(false);
  });

  it('gives 3 new tries when an approval has expired', () => {
    const cases = [aCase(STUDENT_ID, 1, REJECTED), aCase(STUDENT_ID, 2, REJECTED), aCase(STUDENT_ID, 3, EXPIRED)];
    expect(item(AccountType.LOCAL_STUDENT, cases, STUDENT_ID)).toMatchObject({ status: EXPIRED, attemptsLeft: 3 });
    expect(
      item(AccountType.LOCAL_STUDENT, [...cases, aCase(STUDENT_ID, 4, REJECTED)], STUDENT_ID).attemptsLeft,
    ).toBe(2);
  });

  it('asks the international office once: a refusal can only go to a human review', () => {
    const rejected = item(AccountType.INTERNATIONAL_STUDENT, [aCase(INTL_COMPLIANCE, 1, REJECTED)], INTL_COMPLIANCE);
    expect(rejected).toMatchObject({ attemptsLeft: 0, canRequestHumanReview: true });
  });
});
