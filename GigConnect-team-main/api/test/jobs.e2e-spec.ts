import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { JobsService } from '../src/modules/jobs/jobs.service.js';
import { MapsProvider } from '../src/platform/maps/maps-provider.js';
import { MockMapsProvider } from '../src/platform/maps/mock-maps.provider.js';
import { PrismaService } from '../src/platform/prisma/prisma.service.js';
import { createTestApp, FakeMailer, signUpPoster, signUpStudent } from './support/test-app.js';

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const jpeg = () =>
  Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 0x10, 0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1]), Buffer.alloc(300, 7)]);

describe('Post a job (e2e, FR-07)', () => {
  let app: INestApplication<App>;
  let mailer: FakeMailer;
  let prisma: PrismaService;
  const maps = new MockMapsProvider();
  const run = randomUUID().slice(0, 8);
  const http = () => request(app.getHttpServer());

  beforeAll(async () => {
    ({ app, mailer } = await createTestApp((builder) => builder.overrideProvider(MapsProvider).useValue(maps)));
    prisma = app.get(PrismaService);
  });

  afterAll(async () => {
    await app.close();
  });

  /** Screen 21 to 23's example: a café shift in 3 days, 8am to 2pm, RM16 an hour for 6 hours. */
  const job = (overrides: Record<string, unknown> = {}) => {
    const startsAt = new Date(Date.now() + 3 * DAY);
    return {
      type: 'SHORT_TERM',
      title: 'Weekend café crew',
      category: 'FOOD_AND_RETAIL',
      description: 'Weekend breakfast rush, training included.',
      startsAt: startsAt.toISOString(),
      endsAt: new Date(startsAt.getTime() + 6 * HOUR).toISOString(),
      locationName: 'Kopi Corner, SS15 Subang',
      latitude: 3.0757,
      longitude: 101.5864,
      spotsTotal: 4,
      payRateSen: 1600,
      paidMinutes: 360,
      requirements: ['BM + English', 'Closed-toe shoes'],
      ...overrides,
    };
  };

  /** A poster whose identity is approved (BR-02). */
  async function verifiedPoster(name: string) {
    const poster = await signUpPoster(app, `${name}.${run}@example.my`, 'Kopi Corner');
    const upload = async (kind: string) => {
      const body = jpeg();
      const res = await http()
        .post('/v1/verification/documents')
        .set('Authorization', poster.auth)
        .send({ kind, contentType: 'image/jpeg', sizeBytes: body.length })
        .expect(201);
      await fetch(res.body.uploadUrl, { method: 'PUT', headers: res.body.headers, body });
      return res.body.documentId;
    };
    await http()
      .post('/v1/verification/submit')
      .set('Authorization', poster.auth)
      .send({ idDocumentId: await upload('ID_CARD'), selfieDocumentId: await upload('SELFIE'), biometricConsent: true })
      .expect(200);
    return poster;
  }

  const create = (auth: string, body: Record<string, unknown>) => http().post('/v1/jobs').set('Authorization', auth).send(body);

  it('saves a draft with the totals of screen 23, then publishes it for a verified poster', async () => {
    const { auth } = await verifiedPoster('farah');
    const draft = await create(auth, job()).expect(201);
    expect(draft.body).toMatchObject({
      status: 'DRAFT',
      title: 'Weekend café crew',
      spotsTotal: 4,
      totalPerWorkerSen: 9600,
      platformFeeSen: 960,
      posterPaysPerWorkerSen: 10560,
      canEdit: true,
      canCancel: true,
      publishedAt: null,
    });

    const open = await http().post(`/v1/jobs/${draft.body.id}/publish`).set('Authorization', auth).expect(200);
    expect(open.body.status).toBe('OPEN');
    expect(open.body.publishedAt).toEqual(expect.any(String));
    expect((await http().post(`/v1/jobs/${draft.body.id}/publish`).set('Authorization', auth).expect(409)).body.code).toBe(
      'JOB_NOT_A_DRAFT',
    );

    const mine = await http().get('/v1/jobs/mine').set('Authorization', auth).expect(200);
    expect(mine.body.map((j: { id: string }) => j.id)).toEqual([draft.body.id]);
    await http().get('/v1/jobs/mine').expect(401);
  });

  it('keeps the draft when an unverified poster tries to publish (BR-02)', async () => {
    const { auth } = await signUpPoster(app, `unverified.${run}@example.my`);
    const draft = await create(auth, job()).expect(201);
    const refused = await http().post(`/v1/jobs/${draft.body.id}/publish`).set('Authorization', auth).expect(403);
    expect(refused.body.code).toBe('VERIFICATION_REQUIRED');
    const still = await http().get(`/v1/jobs/mine/${draft.body.id}`).set('Authorization', auth).expect(200);
    expect(still.body.status).toBe('DRAFT');
  });

  it('enforces the job limits (leader decision D13)', async () => {
    const { auth } = await signUpPoster(app, `limits.${run}@example.my`);
    const code = async (overrides: Record<string, unknown>) => (await create(auth, job(overrides)).expect(400)).body.code;
    const starts = new Date(Date.now() + 3 * DAY);
    const ends = (hours: number) => new Date(starts.getTime() + hours * HOUR).toISOString();

    // Pay RM5 to RM200 an hour; 1 to 10 spots; 1 to 12 paid hours.
    await create(auth, job({ payRateSen: 499 })).expect(400);
    await create(auth, job({ payRateSen: 20001 })).expect(400);
    await create(auth, job({ payRateSen: 500 })).expect(201);
    await create(auth, job({ spotsTotal: 0 })).expect(400);
    await create(auth, job({ spotsTotal: 11 })).expect(400);
    await create(auth, job({ paidMinutes: 30 })).expect(400);
    await create(auth, job({ title: 'Hi' })).expect(400);
    await create(auth, job({ category: 'CAFE' })).expect(400);
    await create(auth, job({ requirements: ['a', 'b', 'c', 'd', 'e', 'f'] })).expect(400);

    expect(await code({ startsAt: starts.toISOString(), endsAt: ends(13) })).toBe('JOB_TIMES_INVALID');
    expect(await code({ startsAt: starts.toISOString(), endsAt: ends(-1) })).toBe('JOB_TIMES_INVALID');
    // Paid hours go in half-hour steps and fit inside the shift.
    expect(await code({ paidMinutes: 100 })).toBe('JOB_HOURS_INVALID');
    expect(await code({ startsAt: starts.toISOString(), endsAt: ends(4), paidMinutes: 300 })).toBe('JOB_HOURS_INVALID');
    expect(await code({ latitude: 51.5, longitude: -0.12 })).toBe('LOCATION_OUTSIDE_MALAYSIA');
    // Long-term is shown as "Coming soon" (leader decision D11).
    expect(await code({ type: 'LONG_TERM' })).toBe('LONG_TERM_NOT_AVAILABLE');
  });

  it('publishes only a job that starts 2 hours to 90 days from now', async () => {
    const { auth } = await verifiedPoster('window');
    /** Saves a draft that starts this far from now and tries to publish it. */
    const publish = async (startsInMs: number) => {
      const startsAt = new Date(Date.now() + startsInMs);
      const draft = await create(
        auth,
        job({ startsAt: startsAt.toISOString(), endsAt: new Date(startsAt.getTime() + 6 * HOUR).toISOString() }),
      ).expect(201);
      const res = await http().post(`/v1/jobs/${draft.body.id}/publish`).set('Authorization', auth);
      return { status: res.status, code: res.body.code as string | undefined };
    };
    expect(await publish(1 * HOUR)).toEqual({ status: 400, code: 'JOB_STARTS_TOO_SOON' });
    expect(await publish(91 * DAY)).toEqual({ status: 400, code: 'JOB_STARTS_TOO_LATE' });
    expect((await publish(3 * HOUR)).status).toBe(200);
    expect((await publish(89 * DAY)).status).toBe(200);
  });

  it('lets the poster edit, cancel and delete, and nobody else', async () => {
    const owner = await verifiedPoster('owner');
    const other = await signUpPoster(app, `other.${run}@example.my`);
    const draft = await create(owner.auth, job()).expect(201);
    const url = `/v1/jobs/${draft.body.id}`;

    // Somebody else's job looks like one that does not exist.
    await http().get(`/v1/jobs/mine/${draft.body.id}`).set('Authorization', other.auth).expect(404);
    await http().put(url).set('Authorization', other.auth).send(job()).expect(404);
    await http().post(`${url}/publish`).set('Authorization', other.auth).expect(404);
    await http().delete(url).set('Authorization', other.auth).expect(404);

    const edited = await http().put(url).set('Authorization', owner.auth).send(job({ spotsTotal: 2, payRateSen: 2000 })).expect(200);
    expect(edited.body).toMatchObject({ spotsTotal: 2, totalPerWorkerSen: 12000, posterPaysPerWorkerSen: 13200 });

    await http().post(`${url}/publish`).set('Authorization', owner.auth).expect(200);
    // An open job can still be edited while nobody has applied, but not moved to within 2 hours.
    await http().put(url).set('Authorization', owner.auth).send(job({ title: 'Weekend café crew (morning)' })).expect(200);
    const soon = new Date(Date.now() + HOUR);
    const tooSoon = await http()
      .put(url)
      .set('Authorization', owner.auth)
      .send(job({ startsAt: soon.toISOString(), endsAt: new Date(soon.getTime() + 6 * HOUR).toISOString() }))
      .expect(400);
    expect(tooSoon.body.code).toBe('JOB_STARTS_TOO_SOON');
    // Only a draft can be deleted.
    expect((await http().delete(url).set('Authorization', owner.auth).expect(409)).body.code).toBe('JOB_NOT_A_DRAFT');

    const cancelled = await http().post(`${url}/cancel`).set('Authorization', owner.auth).expect(200);
    expect(cancelled.body).toMatchObject({ status: 'CANCELLED', canEdit: false, canCancel: false });
    await http().put(url).set('Authorization', owner.auth).send(job()).expect(409);
    await http().post(`${url}/cancel`).set('Authorization', owner.auth).expect(409);

    const second = await create(owner.auth, job()).expect(201);
    await http().delete(`/v1/jobs/${second.body.id}`).set('Authorization', owner.auth).expect(204);
    await http().get(`/v1/jobs/mine/${second.body.id}`).set('Authorization', owner.auth).expect(404);
  });

  it('is for posters only', async () => {
    const student = await signUpStudent(app, mailer, `student.${run}@sd.taylors.edu.my`);
    expect((await create(student.auth, job()).expect(403)).body.code).toBe('POSTERS_ONLY');
    expect((await http().get('/v1/jobs/mine').set('Authorization', student.auth).expect(403)).body.code).toBe('POSTERS_ONLY');
  });

  it('expires an open job once its start has passed with nobody booked', async () => {
    const { auth } = await verifiedPoster('expiry');
    const draft = await create(auth, job()).expect(201);
    await http().post(`/v1/jobs/${draft.body.id}/publish`).set('Authorization', auth).expect(200);
    await prisma.job.update({ where: { id: draft.body.id }, data: { startsAt: new Date(Date.now() - 1000) } });

    expect(await app.get(JobsService).expireStarted()).toBeGreaterThanOrEqual(1);
    const after = await http().get(`/v1/jobs/mine/${draft.body.id}`).set('Authorization', auth).expect(200);
    expect(after.body).toMatchObject({ status: 'EXPIRED', canEdit: false, canCancel: false });
  });

  describe('address search and "Use my address"', () => {
    it('finds places and answers a repeated search from the cache', async () => {
      const { auth } = await signUpPoster(app, `places.${run}@example.my`);
      const search = vi.spyOn(maps, 'search');
      const query = `Kopi Corner ${run}`;
      const first = await http().get('/v1/places').query({ search: query }).set('Authorization', auth).expect(200);
      expect(first.body).toEqual([
        { name: `${query}, SS15, Subang Jaya, Selangor`, latitude: 3.0757, longitude: 101.5864, area: 'SS15, Subang Jaya' },
      ]);
      // Same text again, in another case: the provider is not asked twice.
      await http().get('/v1/places').query({ search: query.toUpperCase() }).set('Authorization', auth).expect(200);
      expect(search).toHaveBeenCalledTimes(1);

      await http().get('/v1/places').query({ search: 'ab' }).set('Authorization', auth).expect(400);
      await http().get('/v1/places').query({ search: query }).expect(401);

      search.mockRejectedValueOnce(new Error('provider down'));
      const down = await http().get('/v1/places').query({ search: `down ${run}` }).set('Authorization', auth).expect(503);
      expect(down.body.code).toBe('PLACES_UNAVAILABLE');
    });

    it("stores a poster's address on the profile", async () => {
      const { auth } = await signUpPoster(app, `address.${run}@example.my`, 'Kopi Corner');
      const address = { name: 'Kopi Corner, SS15, Subang Jaya, Selangor', latitude: 3.0757, longitude: 101.5864, area: 'SS15, Subang Jaya' };
      const saved = await http().patch('/v1/profile').set('Authorization', auth).send({ address }).expect(200);
      expect(saved.body).toMatchObject({ addressName: address.name, addressArea: 'SS15, Subang Jaya', latitude: 3.0757, longitude: 101.5864 });

      const outside = await http()
        .patch('/v1/profile')
        .set('Authorization', auth)
        .send({ address: { name: 'London', latitude: 51.5, longitude: -0.12 } })
        .expect(400);
      expect(outside.body.code).toBe('LOCATION_OUTSIDE_MALAYSIA');

      const cleared = await http()
        .patch('/v1/profile')
        .set('Authorization', auth)
        .send({ address: { name: '', latitude: 0, longitude: 0 } })
        .expect(200);
      expect(cleared.body).toMatchObject({ addressName: null, addressArea: null, latitude: null, longitude: null });

      const student = await signUpStudent(app, mailer, `noaddress.${run}@sd.taylors.edu.my`);
      const refused = await http().patch('/v1/profile').set('Authorization', student.auth).send({ address }).expect(400);
      expect(refused.body.code).toBe('FIELD_NOT_FOR_ACCOUNT');
    });
  });
});
