import { defineConfig } from 'vitest/config';

// NFR-01 measurement (`pnpm test:perf`). Not part of `pnpm test:e2e` or CI: it seeds 10,000 jobs.
export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['test/perf/**/*.perf-spec.ts'],
    testTimeout: 600_000,
    hookTimeout: 600_000,
  },
});
