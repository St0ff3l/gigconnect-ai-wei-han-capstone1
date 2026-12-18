// Leader decisions of 16 Nov 2026 (docs/minutes/2026-11-16-verification-profile-and-jobs.md).

/** Automatic tries per check before the user must ask for a human review (D6). */
export const MAX_AUTOMATIC_TRIES = 3;
/** A student ID approval lasts 12 months; an identity approval does not expire (D6). */
export const STUDENT_ID_VALID_MONTHS = 12;
/** Uploads: up to 10 MB (D6). */
export const MAX_UPLOAD_BYTES = 10 * 1024 * 1024;
export const PHOTO_CONTENT_TYPES = ['image/jpeg', 'image/png'];
/** An SSM certificate may also be a PDF. */
export const CERTIFICATE_CONTENT_TYPES = [...PHOTO_CONTENT_TYPES, 'application/pdf'];
/** Upload links that were never submitted, per user per day. */
export const MAX_UNSUBMITTED_UPLOADS_PER_DAY = 20;

/** Pre-signed URLs expire in 5 minutes (NFR-06). */
export const SIGNED_URL_TTL = '5m';
/** An upload that is never submitted is deleted after 24 hours. */
export const UNSUBMITTED_UPLOAD_TTL_MS = 24 * 60 * 60 * 1000;
/** Raw ID images are deleted 30 days after the verification decision (BR-14). */
export const DOCUMENT_RETENTION_MS = 30 * 24 * 60 * 60 * 1000;

/** The international office's one-time link works for 14 days (D5). */
export const COMPLIANCE_LINK_TTL_MS = 14 * 24 * 60 * 60 * 1000;

/** SSM registration number as on screen 19 ("e.g. 202301012345"): 12 digits. [VERIFY-MY] */
export const SSM_NUMBER_PATTERN = /^\d{12}$/;
