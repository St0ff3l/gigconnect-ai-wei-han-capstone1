// Leader decisions of 16 Nov 2026 (docs/minutes/2026-11-16-verification-profile-and-jobs.md, D11 to D13).

/** Pay RM5 to RM200 per hour, in sen. The RM5 floor is unconfirmed against the minimum wage (minutes A6). */
export const PAY_RATE_MIN_SEN = 500;
export const PAY_RATE_MAX_SEN = 20_000;
/** 1 to 12 hours, in half-hour steps. */
export const PAID_MINUTES_MIN = 60;
export const PAID_MINUTES_MAX = 12 * 60;
export const PAID_MINUTES_STEP = 30;
/** Register §4: a Job has 1 to 10 spots. */
export const SPOTS_MIN = 1;
export const SPOTS_MAX = 10;
/** The start is at least 2 hours from now and at most 90 days ahead. */
export const START_MIN_LEAD_MS = 2 * 60 * 60 * 1000;
export const START_MAX_AHEAD_MS = 90 * 24 * 60 * 60 * 1000;
/** The poster's own requirement chips (screen 23). */
export const REQUIREMENTS_MAX = 5;
export const REQUIREMENT_MAX_LENGTH = 40;
/** BR-05: the platform fee is 10% of the pay, charged to the poster on top. */
export const PLATFORM_FEE_PERCENT = 10;
