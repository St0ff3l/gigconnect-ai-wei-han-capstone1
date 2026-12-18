import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { metresBetween } from '../src/modules/jobs/job-location.js';
import { MapsProvider } from '../src/platform/maps/maps-provider.js';
import { MockMapsProvider } from '../src/platform/maps/mock-maps.provider.js';
import { PrismaService } from '../src/platform/prisma/prisma.service.js';
import { createTestApp, FakeMailer, signUpPoster, signUpStudent } from './support/test-app.js';

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const jpeg = () =>
  Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 0x10, 0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1]), Buffer.alloc(300, 7)]);

/** Metres north and east of a point, as coordinates. */
const shift = (p: { latitude: number; longitude: number }, north: number, east: number) => ({
  latitude: p.latitude + north / 111_320,
  longitude: p.longitude + east / (111_320 * Math.cos((p.latitude * Math.PI) / 180)),
});

describe('Browse jobs (e2e, FR-08, FR-09)', () => {
  let app: INestApplication<App>;
  let mailer: FakeMailer;
  let prisma: PrismaService;
  const run = randomUUID().slice(0, 8);
  const http = () => request(app.getHttpServer());
  // Each run gets its own spot in Sabah, so jobs from other tests and runs are kilometres away.
  const here = { latitude: 5.5 + Math.random() * 0.8, longitude: 116.2 + Math.random() * 0.8 };

  let student: { auth: string; userId: string };
  let verifiedStudent: { auth: string; userId: string };
  let business: { auth: string; userId: string };
  let individual: { auth: string; userId: string };

  beforeAll(async () => {
    ({ app, mailer } = await createTestApp((builder) => builder.overrideProvider(MapsProvider).useValue(new MockMapsProvider())));
    prisma = app.get(PrismaService);
    student = await signUpStudent(app, mailer, `browse.${run}@sd.taylors.edu.my`);
    verifiedStudent = await signUpStudent(app, mailer, `browse.v.${run}@sd.taylors.edu.my`);
    await verify(verifiedStudent.auth, 'STUDENT_ID_CARD');
    business = await signUpPoster(app, `browse.biz.${run}@example.my`, 'Kopi Corner');
    await verify(business.auth, 'ID_CARD');
    await http()
      .post('/v1/verification/ssm')
      .set('Authorization', business.auth)
      .send({ ssmNumber: '202301012345', certificateDocumentId: await upload(business.auth, 'SSM_CERTIFICATE') })
      .expect(200);
    individual = await signUpPoster(app, `browse.ind.${run}@example.my`);
    await verify(individual.auth, 'ID_CARD');
  });

  afterAll(async () => {
    await app.close();
  });

  async function upload(auth: string, kind: string): Promise<string> {
    const body = jpeg();
    const res = await http()
      .post('/v1/verification/documents')
      .set('Authorization', auth)
      .send({ kind, contentType: 'image/jpeg', sizeBytes: body.length })
      .expect(201);
    await fetch(res.body.uploadUrl, { method: 'PUT', headers: res.body.headers, body });
    return res.body.documentId;
  }

  async function verify(auth: string, idKind: string) {
    await http()
      .post('/v1/verification/submit')
      .set('Authorization', auth)
      .send({ idDocumentId: await upload(auth, idKind), selfieDocumentId: await upload(auth, 'SELFIE'), biometricConsent: true })
      .expect(200);
  }

  /** Posts and publishes a job `north` and `east` metres from `here`. Returns its ID and exact place. */
  async function post(poster: { auth: string }, overrides: Record<string, unknown> = {}, north = 0, east = 0) {
    const place = shift(here, north, east);
    const startsAt = new Date(Date.now() + 3 * DAY);
    const body = {
      type: 'SHORT_TERM',
      title: 'Weekend café crew',
      category: 'FOOD_AND_RETAIL',
      description: 'Weekend breakfast rush, training included.',
      startsAt: startsAt.toISOString(),
      endsAt: new Date(startsAt.getTime() + 6 * HOUR).toISOString(),
      locationName: `Kopi Corner ${run}, Jalan Exact 7, Kota Kinabalu`,
      area: 'Likas, Kota Kinabalu',
      ...place,
      spotsTotal: 4,
      payRateSen: 1600,
      paidMinutes: 360,
      requirements: ['Closed-toe shoes'],
      ...overrides,
    };
    const draft = await http().post('/v1/jobs').set('Authorization', poster.auth).send(body).expect(201);
    await http().post(`/v1/jobs/${draft.body.id}/publish`).set('Authorization', poster.auth).expect(200);
    return { id: draft.body.id as string, place, locationName: body.locationName };
  }

  const list = (auth: string, query: Record<string, unknown> = {}) =>
    http()
      .get('/v1/jobs/browse')
      .set('Authorization', auth)
      .query({ ...here, ...query });

  const ids = (body: { jobs: { id: string }[] }) => body.jobs.map((j) => j.id);

  it('lists open jobs nearest first, with the area, distance and money of screen 06 (D5)', async () => {
    const near = await post(business, { title: `Near ${run}` }, 0, 1500);
    const far = await post(individual, { title: `Far ${run}` }, 0, 4000);
    const res = await list(student.auth, { radiusKm: 10 }).expect(200);
    expect(ids(res.body).indexOf(near.id)).toBeLessThan(ids(res.body).indexOf(far.id));
    const card = res.body.jobs.find((j: { id: string }) => j.id === near.id);
    expect(card).toMatchObject({
      title: `Near ${run}`,
      area: 'Likas, Kota Kinabalu',
      businessName: 'Kopi Corner',
      ssmVerified: true,
      payRateSen: 1600,
      paidMinutes: 360,
      totalPerWorkerSen: 9600,
      spotsTotal: 4,
      spotsLeft: 4,
    });
    // 1.5 km away, measured to a point 200 to 500 m off, rounded to 0.1 km.
    expect(card.distanceKm).toBeGreaterThanOrEqual(1);
    expect(card.distanceKm).toBeLessThanOrEqual(2);
    expect(Math.round(card.distanceKm * 10)).toBe(card.distanceKm * 10);
    // An individual poster is not named (D14).
    expect(res.body.jobs.find((j: { id: string }) => j.id === far.id).businessName).toBeNull();
    expect(res.body.total).toBeGreaterThanOrEqual(2);
  });

  it('applies the distance, category, pay, date, search and SSM filters (screen 32, D6, D9)', async () => {
    const tag = randomUUID().slice(0, 6);
    const cafe = await post(business, { title: `Barista ${tag}`, payRateSen: 1500 }, 300, 0);
    const usher = await post(individual, { title: `Usher ${tag}`, category: 'EVENTS', payRateSen: 1200 }, 0, 6000);
    const later = await post(individual, {
      title: `Tutor ${tag}`,
      category: 'TUTORING',
      payRateSen: 2000,
      startsAt: new Date(Date.now() + 20 * DAY).toISOString(),
      endsAt: new Date(Date.now() + 20 * DAY + 2 * HOUR).toISOString(),
      paidMinutes: 120,
    }, -400, 0);
    const found = async (query: Record<string, unknown>) => ids((await list(student.auth, { search: tag, ...query }).expect(200)).body);

    expect(await found({ radiusKm: 25 })).toEqual(expect.arrayContaining([cafe.id, usher.id, later.id]));
    expect(await found({ radiusKm: 3 })).not.toContain(usher.id);
    expect(await found({ radiusKm: 25, category: 'EVENTS' })).toEqual([usher.id]);
    expect(await found({ radiusKm: 25, minPayRateSen: 1500 })).toEqual(expect.arrayContaining([cafe.id, later.id]));
    expect(await found({ radiusKm: 25, minPayRateSen: 1500 })).not.toContain(usher.id);
    expect(
      await found({ radiusKm: 25, startsFrom: new Date(Date.now() + 10 * DAY).toISOString(), startsBefore: new Date(Date.now() + 30 * DAY).toISOString() }),
    ).toEqual([later.id]);
    expect(await found({ radiusKm: 25, ssmVerifiedOnly: true })).toEqual([cafe.id]);
    expect(await found({ radiusKm: 25, search: `Barista ${tag}` })).toEqual([cafe.id]);
    // A % in the search is a character, not a wildcard.
    expect(await found({ radiusKm: 25, search: `%${tag}` })).toEqual([]);
    const counted = await list(student.auth, { search: tag, radiusKm: 25 }).expect(200);
    expect(counted.body.total).toBe(3);
  });

  it('lists only OPEN jobs before their start (D8)', async () => {
    const tag = randomUUID().slice(0, 6);
    const open = await post(business, { title: `Open ${tag}` });
    const cancelled = await post(business, { title: `Cancelled ${tag}` });
    await http().post(`/v1/jobs/${cancelled.id}/cancel`).set('Authorization', business.auth).expect(200);
    const draft = await http()
      .post('/v1/jobs')
      .set('Authorization', business.auth)
      .send({ ...(await jobBody(`Draft ${tag}`)) })
      .expect(201);
    const started = await post(business, { title: `Started ${tag}` });
    await prisma.job.update({ where: { id: started.id }, data: { startsAt: new Date(Date.now() - 60_000) } });

    const listed = ids((await list(student.auth, { search: tag }).expect(200)).body);
    expect(listed).toEqual([open.id]);
    for (const id of [cancelled.id, draft.body.id, started.id]) {
      await http().get(`/v1/jobs/browse/${id}`).set('Authorization', student.auth).query(here).expect(404);
    }
  });

  async function jobBody(title: string) {
    const startsAt = new Date(Date.now() + 3 * DAY);
    return {
      type: 'SHORT_TERM',
      title,
      category: 'OTHER',
      description: 'A draft that is never posted.',
      startsAt: startsAt.toISOString(),
      endsAt: new Date(startsAt.getTime() + 2 * HOUR).toISOString(),
      locationName: 'Somewhere exact',
      ...here,
      spotsTotal: 1,
      payRateSen: 1000,
      paidMinutes: 120,
      requirements: [],
    };
  }

  it('shows the job detail with the poster badges, and locks Apply until the student is verified (FR-09, D1)', async () => {
    const job = await post(business, { title: `Detail ${run}`, requirements: ['BM + English', 'Closed-toe shoes'] });
    const locked = await http().get(`/v1/jobs/browse/${job.id}`).set('Authorization', student.auth).query(here).expect(200);
    expect(locked.body).toMatchObject({
      id: job.id,
      title: `Detail ${run}`,
      description: 'Weekend breakfast rush, training included.',
      requirements: ['BM + English', 'Closed-toe shoes'],
      businessName: 'Kopi Corner',
      posterVerified: true,
      ssmVerified: true,
      canApply: false,
      applyBlockedBy: 'VERIFICATION_REQUIRED',
    });
    const open = await http().get(`/v1/jobs/browse/${job.id}`).set('Authorization', verifiedStudent.auth).query(here).expect(200);
    expect(open.body).toMatchObject({ canApply: true, applyBlockedBy: null });
  });

  it('never sends a student the exact coordinates or the address (D2)', async () => {
    const job = await post(individual, { title: `Private ${run}` }, 800, 800);
    const exact = await prisma.job.findUniqueOrThrow({ where: { id: job.id } });
    const bodies = [
      (await list(student.auth, { radiusKm: 25 }).expect(200)).body,
      (await http().get(`/v1/jobs/browse/${job.id}`).set('Authorization', student.auth).query(here).expect(200)).body,
    ];
    for (const body of bodies) {
      const text = JSON.stringify(body);
      for (const forbidden of ['"latitude"', '"longitude"', '"locationName"', '"posterId"', 'Jalan Exact', job.locationName]) {
        expect(text).not.toContain(forbidden);
      }
      // No number in the answer is the exact latitude or longitude, to any precision.
      const numbers = [...text.matchAll(/-?\d+\.\d+/g)].map((m) => Number(m[0]));
      for (const n of numbers) {
        expect(Math.abs(n - exact.latitude)).toBeGreaterThan(1e-4);
        expect(Math.abs(n - exact.longitude)).toBeGreaterThan(1e-4);
      }
    }
    const shown = bodies[1];
    const offset = metresBetween(exact, { latitude: shown.approxLatitude, longitude: shown.approxLongitude });
    expect(offset).toBeGreaterThanOrEqual(199);
    expect(offset).toBeLessThanOrEqual(501);
    // The approximate point stays the same on every call, so it cannot be averaged out.
    const again = await http().get(`/v1/jobs/browse/${job.id}`).set('Authorization', student.auth).query(here).expect(200);
    expect([again.body.approxLatitude, again.body.approxLongitude]).toEqual([shown.approxLatitude, shown.approxLongitude]);
  });

  it('keeps the approximate point when the poster edits other fields, and moves it with the place', async () => {
    const job = await post(business, { title: `Edit ${run}` });
    const before = await prisma.job.findUniqueOrThrow({ where: { id: job.id } });
    const mine = (await http().get(`/v1/jobs/mine/${job.id}`).set('Authorization', business.auth).expect(200)).body;
    const { id: _id, status: _s, totalPerWorkerSen: _t, platformFeeSen: _p, posterPaysPerWorkerSen: _pp, canEdit: _ce, canCancel: _cc, publishedAt: _pa, createdAt: _ca, ...input } = mine;
    await http().put(`/v1/jobs/${job.id}`).set('Authorization', business.auth).send({ ...input, title: `Edited ${run}` }).expect(200);
    const same = await prisma.job.findUniqueOrThrow({ where: { id: job.id } });
    expect([same.approxLatitude, same.approxLongitude]).toEqual([before.approxLatitude, before.approxLongitude]);
    const moved = shift(here, 2000, 0);
    await http().put(`/v1/jobs/${job.id}`).set('Authorization', business.auth).send({ ...input, ...moved }).expect(200);
    const after = await prisma.job.findUniqueOrThrow({ where: { id: job.id } });
    expect(metresBetween(moved, { latitude: after.approxLatitude, longitude: after.approxLongitude })).toBeLessThanOrEqual(501);
  });

  it('is for signed-in students only (D1)', async () => {
    await http().get('/v1/jobs/browse').query(here).expect(401);
    const res = await list(business.auth).expect(403);
    expect(res.body.code).toBe('STUDENTS_ONLY');
    await http().get(`/v1/jobs/browse/${randomUUID()}`).set('Authorization', business.auth).query(here).expect(403);
  });

  it('refuses a missing position and a distance that is not one of the choices', async () => {
    await http().get('/v1/jobs/browse').set('Authorization', student.auth).expect(400);
    await list(student.auth, { radiusKm: 7 }).expect(400);
    await list(student.auth, { latitude: 99 }).expect(400);
  });

  it('gives the area with each address search result', async () => {
    const res = await http().get('/v1/places').set('Authorization', business.auth).query({ search: 'Kopi Corner' }).expect(200);
    expect(res.body[0]).toMatchObject({ area: 'SS15, Subang Jaya' });
  });
});
