// 10,000 OPEN jobs around the Klang Valley, to measure the radius search against NFR-01
// ("radius search over 10,000 jobs ≤ 500 ms p95"). Run with `pnpm db:seed:perf`; measure with
// `pnpm test:perf`. Development and test databases only: it refuses to run in production.
//
// Safe to run again: it removes the jobs and posters it made before (emails @perf.gigconnect.test)
// and makes them again. It is kept apart from `prisma/seed.ts` so the normal seed stays small.
import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { AccountType, JobCategory, JobStatus, JobType } from '../src/generated/prisma/enums.js';
import { approximatePoint } from '../src/modules/jobs/job-location.js';

export const PERF_JOBS = 10_000;
export const PERF_EMAIL_DOMAIN = 'perf.gigconnect.test';
const POSTERS = 50;
/** Kuala Lumpur city centre; jobs fall within about 30 km of it. */
export const KL = { latitude: 3.139, longitude: 101.6869 };
const SPREAD_METRES = 30_000;

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const CATEGORIES = Object.values(JobCategory);
const TITLES = ['Weekend café crew', 'Event usher', 'Maths tutor', 'Retail assistant', 'Booth promoter', 'Kitchen helper'];

/** Deterministic, so every run measures the same data. */
function lcg(seed: number) {
  let s = seed >>> 0;
  return () => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return s / 2 ** 32;
  };
}

export async function seedPerf(prisma: PrismaClient): Promise<number> {
  if (process.env['NODE_ENV'] === 'production') throw new Error('seed-perf is for development and test databases only.');
  const random = lcg(20261210);

  await prisma.user.deleteMany({ where: { email: { endsWith: `@${PERF_EMAIL_DOMAIN}` } } });
  const posters = await prisma.user.createManyAndReturn({
    data: Array.from({ length: POSTERS }, (_, i) => ({
      email: `poster${i}@${PERF_EMAIL_DOMAIN}`,
      // Not an Argon2 hash, so nobody can sign in as these accounts.
      passwordHash: 'perf-seed-no-login',
      fullName: `Perf Poster ${i}`,
      phone: '+60120000000',
      accountType: i % 2 ? AccountType.BUSINESS_POSTER : AccountType.INDIVIDUAL_POSTER,
    })),
    select: { id: true },
  });

  const now = Date.now();
  const rows = Array.from({ length: PERF_JOBS }, (_, i) => {
    // Uniform over a disc of SPREAD_METRES around KL.
    const r = SPREAD_METRES * Math.sqrt(random());
    const b = random() * 2 * Math.PI;
    const latitude = KL.latitude + (r * Math.cos(b)) / 111_320;
    const longitude = KL.longitude + (r * Math.sin(b)) / (111_320 * Math.cos((KL.latitude * Math.PI) / 180));
    const approx = approximatePoint({ latitude, longitude }, random);
    const startsAt = new Date(now + DAY + Math.floor(random() * 60) * DAY + Math.floor(random() * 12) * HOUR);
    const hours = 2 + Math.floor(random() * 7);
    return {
      posterId: posters[i % POSTERS]!.id,
      status: JobStatus.OPEN,
      type: JobType.SHORT_TERM,
      title: `${TITLES[i % TITLES.length]} ${i}`,
      category: CATEGORIES[i % CATEGORIES.length]!,
      description: 'Seeded for the NFR-01 radius-search measurement.',
      startsAt,
      endsAt: new Date(startsAt.getTime() + hours * HOUR),
      locationName: `Perf place ${i}`,
      area: 'Perf area',
      latitude,
      longitude,
      approxLatitude: approx.latitude,
      approxLongitude: approx.longitude,
      spotsTotal: 1 + (i % 10),
      payRateSen: 800 + Math.floor(random() * 25) * 100,
      paidMinutes: hours * 60,
      requirements: [],
      publishedAt: new Date(now),
    };
  });
  for (let i = 0; i < rows.length; i += 1000) {
    await prisma.job.createMany({ data: rows.slice(i, i + 1000) });
  }
  await prisma.$executeRaw`ANALYZE jobs.jobs`;
  return rows.length;
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: process.env['DATABASE_URL']! }) });
  seedPerf(prisma)
    .then((n) => console.log(`Seeded ${n} open jobs around Kuala Lumpur for the NFR-01 measurement.`))
    .finally(() => prisma.$disconnect());
}
