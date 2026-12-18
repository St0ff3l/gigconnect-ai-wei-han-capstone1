// Browse jobs (FR-08). Values from the browse-jobs minutes of 20 Nov and 10 Dec 2026.

/** The distance choices of the filter sheet (screen 32), in km. */
export const RADIUS_CHOICES_KM = [1, 3, 5, 10, 25] as const;
export const DEFAULT_RADIUS_KM = 10;
/** Jobs returned at once. The phone shows the first page and asks for no more. */
export const DEFAULT_PAGE = 50;
export const MAX_PAGE = 100;
