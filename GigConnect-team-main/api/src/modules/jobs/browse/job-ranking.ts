/**
 * The order of the student's job list (FR-08).
 *
 * Until Ai Wei Han's rule-based "Top matches" exists (pending-decisions minutes D6, ADR-10), jobs
 * are sorted by distance, then start time, and no "Top matches" label is shown (browse-jobs
 * minutes D5, 10 Dec 2026). This is the one place the order is decided: replace `rankJobs`
 * and nothing else changes. The search hands it up to CANDIDATE_LIMIT of the nearest matching
 * jobs.
 */
export const CANDIDATE_LIMIT = 200;

export interface RankCandidate {
  id: string;
  /** From the student to the job's approximate point (browse-jobs minutes D2). */
  distanceMetres: number;
  startsAt: Date;
}

/** What is known about the student. Empty for now; a matching rule would add skills here. */
export type StudentContext = Record<string, never>;

export function rankJobs<T extends RankCandidate>(jobs: readonly T[], _student: StudentContext = {}): T[] {
  return [...jobs].sort(
    (a, b) =>
      a.distanceMetres - b.distanceMetres ||
      a.startsAt.getTime() - b.startsAt.getTime() ||
      a.id.localeCompare(b.id),
  );
}
