import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { performance } from 'node:perf_hooks';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { KL, PERF_JOBS, seedPerf } from '../../prisma/seed-perf.js';
import { RADIUS_CHOICES_KM } from '../../src/modules/jobs/browse/browse.constants.js';
import { PrismaService } from '../../src/platform/prisma/prisma.service.js';
import { createTestApp, FakeMailer, signUpStudent } from '../support/test-app.js';

/**
 * NFR-01: "radius search over 10,000 jobs ≤ 500 ms p95". Each request goes through the whole API
 * in this process: HTTP, the sign-in check, validation, the raw PostGIS query, the count, the
 * ranking and the poster look-ups. Run with `pnpm test:perf` against the Docker Compose database.
 */
const REQUESTS = 500;
const WARM_UP = 30;
const P95_LIMIT_MS = 500;

describe('Browse jobs radius search (NFR-01)', () => {
  let app: INestApplication<App>;
  let mailer: FakeMailer;
  let auth: string;

  beforeAll(async () => {
    ({ app, mailer } = await createTestApp());
    const prisma = app.get(PrismaService);
    await seedPerf(prisma);
    const open = await prisma.job.count({ where: { status: 'OPEN' } });
    expect(open).toBeGreaterThanOrEqual(PERF_JOBS);
    ({ auth } = await signUpStudent(app, mailer, `perf.${randomUUID().slice(0, 8)}@sd.taylors.edu.my`));
  });

  afterAll(async () => {
    await app.close();
  });

  /** A student somewhere within 20 km of KL, with a random mix of filters. */
  function randomQuery(i: number) {
    const r = 20_000 * Math.sqrt(Math.random());
    const b = Math.random() * 2 * Math.PI;
    const q: Record<string, unknown> = {
      latitude: KL.latitude + (r * Math.cos(b)) / 111_320,
      longitude: KL.longitude + (r * Math.sin(b)) / (111_320 * Math.cos((KL.latitude * Math.PI) / 180)),
      radiusKm: RADIUS_CHOICES_KM[i % RADIUS_CHOICES_KM.length],
    };
    if (i % 3 === 0) q['category'] = ['FOOD_AND_RETAIL', 'EVENTS', 'TUTORING', 'OTHER'][i % 4];
    if (i % 4 === 0) q['minPayRateSen'] = 1500;
    if (i % 5 === 0) q['startsFrom'] = new Date(Date.now() + 7 * 86_400_000).toISOString();
    if (i % 7 === 0) q['search'] = 'tutor';
    return q;
  }

  it(`answers ${REQUESTS} searches over ${PERF_JOBS} jobs within ${P95_LIMIT_MS} ms at p95`, async () => {
    const http = () => request(app.getHttpServer());
    for (let i = 0; i < WARM_UP; i++) await http().get('/v1/jobs/browse').set('Authorization', auth).query(randomQuery(i)).expect(200);

    const times: number[] = [];
    const matched: number[] = [];
    for (let i = 0; i < REQUESTS; i++) {
      const started = performance.now();
      const res = await http().get('/v1/jobs/browse').set('Authorization', auth).query(randomQuery(i)).expect(200);
      times.push(performance.now() - started);
      matched.push(res.body.total);
    }
    times.sort((a, b) => a - b);
    const at = (p: number) => times[Math.min(times.length - 1, Math.ceil((p / 100) * times.length) - 1)]!;
    const result = {
      requests: REQUESTS,
      jobs: PERF_JOBS,
      p50: +at(50).toFixed(1),
      p95: +at(95).toFixed(1),
      p99: +at(99).toFixed(1),
      max: +times.at(-1)!.toFixed(1),
      medianMatches: matched.sort((a, b) => a - b)[Math.floor(matched.length / 2)],
      maxMatches: matched.at(-1),
    };
    console.log('NFR-01 browse search (ms):', JSON.stringify(result));
    expect(result.p95).toBeLessThanOrEqual(P95_LIMIT_MS);
  });

  it('uses the GiST index on the approximate point', async () => {
    const prisma = app.get(PrismaService);
    const plan = await prisma.$queryRawUnsafe<{ 'QUERY PLAN': string }[]>(`
      EXPLAIN SELECT id FROM jobs.jobs j
      WHERE j.status = 'OPEN' AND j.starts_at > now()
        AND ST_DWithin(j.approx_location, ST_SetSRID(ST_MakePoint(${KL.longitude}, ${KL.latitude}), 4326)::geography, 5000)`);
    const text = plan.map((r) => r['QUERY PLAN']).join('\n');
    console.log(text);
    expect(text).toContain('jobs_open_approx_location_idx');
  });
});
