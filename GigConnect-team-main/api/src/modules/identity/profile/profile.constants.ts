// Leader decisions of 16 Nov 2026 (docs/minutes/2026-11-16-verification-profile-and-jobs.md, D7 to D9).

/** A student picks up to 10 skills from the fixed list. */
export const MAX_SKILLS = 10;
export const STUDENT_ABOUT_MAX = 300;
export const POSTER_ABOUT_MAX = 500;

/** Profile photos: JPEG or PNG, up to 5 MB. */
export const PHOTO_CONTENT_TYPES = ['image/jpeg', 'image/png'];
export const PHOTO_MAX_BYTES = 5 * 1024 * 1024;
/** Upload links per user per day, so the private bucket cannot be filled (proposed value). */
export const PHOTO_UPLOADS_PER_DAY = 20;
/** Pre-signed URLs expire in 5 minutes (NFR-06). */
export const SIGNED_URL_TTL = '5m';

/** AI profile chat: what one conversation and one student may send. */
export const ASSISTANT_MAX_MESSAGES = 20;
export const ASSISTANT_MESSAGE_MAX = 1000;
export const ASSISTANT_TURNS_PER_HOUR = 40;
