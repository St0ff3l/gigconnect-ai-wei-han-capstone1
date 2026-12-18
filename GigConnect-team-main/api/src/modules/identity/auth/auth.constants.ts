/** Access token lifetime (NFR-05). */
export const ACCESS_TOKEN_TTL_SECONDS = 15 * 60;
/** Refresh token lifetime, renewed on every refresh (leader decision, 16 Nov 2026). */
export const REFRESH_TOKEN_TTL_SECONDS = 30 * 24 * 60 * 60;
/**
 * A refresh token used again within 20 seconds of its rotation gets the same new session back
 * instead of signing the user out: two requests from one app, or two browser tabs, that refresh
 * at the same moment are not a stolen token.
 */
export const REFRESH_REUSE_GRACE_SECONDS = 20;

/** Email and password-reset codes: 6 digits, 10 minutes, 5 tries, 60 s between sends. */
export const CODE_TTL_SECONDS = 10 * 60;
export const CODE_MAX_ATTEMPTS = 5;
export const CODE_RESEND_SECONDS = 60;
/**
 * At most 10 codes of one kind per account per 24 hours. With 5 tries each, a guesser gets 50
 * tries a day at a 1-in-a-million code, instead of one new code every minute (proposed value).
 */
export const CODE_SENDS_PER_DAY = 10;
export const CODE_SENDS_WINDOW_SECONDS = 24 * 60 * 60;

/** 5 wrong passwords lock the email for 15 minutes (leader decision; screen 30b). */
export const LOGIN_MAX_FAILURES = 5;
export const LOGIN_LOCK_SECONDS = 15 * 60;

/** Web refresh-token cookie (ADR-13): httpOnly, sent only to the auth routes. */
export const REFRESH_COOKIE = 'gc_refresh';
export const REFRESH_COOKIE_PATH = '/v1/auth';
