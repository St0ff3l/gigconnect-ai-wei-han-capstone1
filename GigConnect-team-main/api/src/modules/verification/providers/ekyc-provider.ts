export const VERIFICATION_CHECKS = ['PHOTO_CLEAR', 'NAME_MATCHES', 'ID_CURRENT', 'FACE_MATCHES'] as const;
export const CHECK_RESULTS = ['PASSED', 'FAILED', 'NOT_CHECKED'] as const;

/** One line of the result screen (screen 31), e.g. "Photo is clear: Failed". */
export interface VerificationCheck {
  check: (typeof VERIFICATION_CHECKS)[number];
  result: (typeof CHECK_RESULTS)[number];
}

/** UNCLEAR sends the case to the admin queue (ADR-14). */
export type ProviderOutcome = 'APPROVED' | 'REJECTED' | 'UNCLEAR';

export interface EkycDocument {
  /** Key in the private bucket (ADR-08). */
  storageKey: string;
  contentType: string;
  originalName: string | null;
  sha256: string | null;
}

export interface EkycSubject {
  fullName: string;
  /** Students only. */
  universityName?: string;
}

export interface EkycResult {
  outcome: ProviderOutcome;
  /** The provider's own id for this check; kept after the images are deleted (BR-14). */
  reference: string;
  checks: VerificationCheck[];
  /** Shown to the user when the outcome is REJECTED. */
  reason?: string;
}

/**
 * eKYC port (NFR-10): ID document reading, selfie liveness and face match. The adapter decides
 * the confidence threshold below which a result is UNCLEAR (D-06, owner: AI engineer).
 */
export abstract class EkycProvider {
  abstract readonly name: string;
  /** FR-03: is this a current student ID card in the subject's name? */
  abstract checkStudentId(subject: EkycSubject, card: EkycDocument): Promise<EkycResult>;
  /** FR-03, FR-04: is the ID readable, and is the selfie the person on it? */
  abstract checkIdentity(subject: EkycSubject, idDocument: EkycDocument, selfie: EkycDocument): Promise<EkycResult>;
}
