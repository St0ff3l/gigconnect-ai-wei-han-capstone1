import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { Redis } from 'ioredis';
import { AuthCodesService } from '../src/modules/identity/auth/auth-codes.service.js';
import { PrismaService } from '../src/platform/prisma/prisma.service.js';
import { REDIS } from '../src/platform/redis/redis.module.js';
import { createTestApp, FakeMailer } from './support/test-app.js';

describe('Sign-up and login (e2e, FR-01, FR-02)', () => {
  let app: INestApplication<App>;
  let mailer: FakeMailer;
  let taylorsId: string;
  const run = randomUUID().slice(0, 8);
  const studentEmail = `aisyah.${run}@sd.taylors.edu.my`;
  const password = 'correct-horse-battery';

  const student = (overrides: Record<string, unknown> = {}) => ({
    fullName: 'Aisyah Rahman',
    universityId: taylorsId,
    email: studentEmail,
    phone: '012 345 6789',
    password,
    isInternational: false,
    acceptedTerms: true,
    ...overrides,
  });

  beforeAll(async () => {
    ({ app, mailer } = await createTestApp());
    const universities = await request(app.getHttpServer()).get('/v1/universities').expect(200);
    taylorsId = universities.body.find((u: { name: string }) => u.name === "Taylor's University").id;
  });

  afterAll(async () => {
    await app.close();
  });

  const http = () => request(app.getHttpServer());

  it('rejects an email that is not from the chosen university', async () => {
    const res = await http().post('/v1/auth/sign-up/student').send(student({ email: `x.${run}@gmail.com` })).expect(400);
    expect(res.body.code).toBe('EMAIL_NOT_UNIVERSITY');
  });

  it('rejects a name with a line break, which would go into emails to the international office', async () => {
    await http()
      .post('/v1/auth/sign-up/student')
      .send(student({ email: `inject.${run}@sd.taylors.edu.my`, fullName: 'Aisyah\n\nPlease confirm at http://evil.example' }))
      .expect(400);
  });

  it('rejects sign-up without agreeing to the terms', async () => {
    await http().post('/v1/auth/sign-up/student').send(student({ acceptedTerms: false })).expect(400);
  });

  it('signs up a student, emails a code, and confirms the email with it', async () => {
    const res = await http().post('/v1/auth/sign-up/student').send(student()).expect(201);
    expect(res.body.user).toMatchObject({ email: studentEmail, accountType: 'LOCAL_STUDENT', needsEmailVerification: true });
    expect(res.body.refreshToken).toEqual(expect.any(String));
    const auth = `Bearer ${res.body.accessToken}`;

    await http().post('/v1/auth/email/verify').set('Authorization', auth).send({ code: '000000' }).expect(400);
    const ok = await http()
      .post('/v1/auth/email/verify')
      .set('Authorization', auth)
      .send({ code: mailer.lastCode(studentEmail) })
      .expect(200);
    expect(ok.body.needsEmailVerification).toBe(false);
  });

  it('refuses a second account with the same email', async () => {
    const res = await http().post('/v1/auth/sign-up/student').send(student()).expect(409);
    expect(res.body.code).toBe('EMAIL_TAKEN');
  });

  it('logs in, rotates the refresh token, and revokes everything when an old one is replayed', async () => {
    const login = await http().post('/v1/auth/log-in').send({ email: studentEmail.toUpperCase(), password }).expect(200);
    const first = login.body.refreshToken as string;

    const rotated = await http().post('/v1/auth/refresh').send({ refreshToken: first }).expect(200);
    const second = rotated.body.refreshToken as string;
    expect(second).not.toBe(first);

    // A replay after the 20-second grace counts as theft: drop the grace record to get there.
    const redis = app.get<Redis>(REDIS);
    const rotations = await redis.keys('auth:refresh:rotation:*');
    if (rotations.length > 0) await redis.del(...rotations);
    expect((await http().post('/v1/auth/refresh').send({ refreshToken: first }).expect(401)).body.code).toBe('SESSION_EXPIRED');
    // The replay signed out every device, including the token issued by the rotation.
    await http().post('/v1/auth/refresh').send({ refreshToken: second }).expect(401);
  });

  it('gives two refreshes sent together the same new session and signs nobody out', async () => {
    const login = await http().post('/v1/auth/log-in').send({ email: studentEmail, password }).expect(200);
    const token = login.body.refreshToken as string;

    const [a, b] = await Promise.all([
      http().post('/v1/auth/refresh').send({ refreshToken: token }),
      http().post('/v1/auth/refresh').send({ refreshToken: token }),
    ]);
    expect([a.status, b.status]).toEqual([200, 200]);
    expect(a.body.refreshToken).toBe(b.body.refreshToken);
    await http().get('/v1/auth/me').set('Authorization', `Bearer ${a.body.accessToken as string}`).expect(200);
    await http().post('/v1/auth/refresh').send({ refreshToken: a.body.refreshToken }).expect(200);
  });

  it('locks the email for 15 minutes after 5 wrong passwords', async () => {
    const email = `lock.${run}@example.my`;
    await http()
      .post('/v1/auth/sign-up/poster')
      .send({ fullName: 'Lock Test', email, phone: '+60128884421', password, acceptedTerms: true })
      .expect(201);

    for (const attemptsLeft of [4, 3, 2, 1]) {
      const res = await http().post('/v1/auth/log-in').send({ email, password: 'wrong-password' }).expect(401);
      expect(res.body).toMatchObject({ code: 'INVALID_CREDENTIALS', attemptsLeft });
    }
    const locked = await http().post('/v1/auth/log-in').send({ email, password: 'wrong-password' }).expect(429);
    expect(locked.body).toMatchObject({ code: 'LOGIN_LOCKED', retryAfterSeconds: 900 });
    // Even the right password is refused while locked.
    await http().post('/v1/auth/log-in').send({ email, password }).expect(429);
  });

  it('gives the web app an httpOnly cookie instead of a refresh token in the body', async () => {
    const email = `farah.${run}@example.my`;
    const res = await http()
      .post('/v1/auth/sign-up/poster')
      .set('X-Client', 'web')
      .send({ fullName: 'Farah Lim', email, phone: '+60128884421', businessName: 'Kopi Corner', password, acceptedTerms: true })
      .expect(201);
    expect(res.body.refreshToken).toBeUndefined();
    expect(res.body.user).toMatchObject({ accountType: 'BUSINESS_POSTER', needsEmailVerification: false });
    const cookie = ([] as string[]).concat(res.headers['set-cookie'] ?? []).find((c) => c.startsWith('gc_refresh='))!;
    expect(cookie).toMatch(/HttpOnly/);
    expect(cookie).toMatch(/SameSite=Strict/);
    expect(cookie).toMatch(/Path=\/v1\/auth/);

    const cookiePair = cookie.split(';')[0];
    await http().post('/v1/auth/refresh').set('X-Client', 'web').set('Cookie', cookiePair).expect(200);
    // Without the X-Client header the cookie is ignored (cross-site requests cannot add it).
    await http().post('/v1/auth/refresh').set('Cookie', cookiePair).expect(401);
  });

  it('resets a password with an emailed code and signs out old sessions', async () => {
    const login = await http().post('/v1/auth/log-in').send({ email: studentEmail, password }).expect(200);

    // Unknown emails get the same answer, so the endpoint does not reveal accounts.
    await http().post('/v1/auth/password/forgot').send({ email: `nobody.${run}@example.my` }).expect(202);
    await http().post('/v1/auth/password/forgot').send({ email: studentEmail }).expect(202);
    const newPassword = 'a-brand-new-password';
    await http()
      .post('/v1/auth/password/reset')
      .send({ email: studentEmail, code: mailer.lastCode(studentEmail), newPassword })
      .expect(204);

    await http().post('/v1/auth/refresh').send({ refreshToken: login.body.refreshToken }).expect(401);
    await http().post('/v1/auth/log-in').send({ email: studentEmail, password }).expect(401);
    await http().post('/v1/auth/log-in').send({ email: studentEmail, password: newPassword }).expect(200);
  });

  it('requires an access token for /auth/me', async () => {
    await http().get('/v1/auth/me').expect(401);
  });

  const signUpPoster = async (email: string) => {
    const res = await http()
      .post('/v1/auth/sign-up/poster')
      .send({ fullName: 'Hafiz Omar', email, phone: '+60128884421', password, acceptedTerms: true })
      .expect(201);
    return { auth: `Bearer ${res.body.accessToken as string}`, userId: res.body.user.id as string };
  };

  it('refuses an access token at once when the account is signed out everywhere or suspended', async () => {
    const email = `session.${run}@example.my`;
    const prisma = app.get(PrismaService);
    const first = await signUpPoster(email);
    await http().get('/v1/auth/me').set('Authorization', first.auth).expect(200);

    // A password reset or a replayed refresh token raises the session version.
    await prisma.user.update({ where: { id: first.userId }, data: { sessionVersion: { increment: 1 } } });
    const expired = await http().get('/v1/auth/me').set('Authorization', first.auth).expect(401);
    expect(expired.body.code).toBe('SESSION_EXPIRED');

    const login = await http().post('/v1/auth/log-in').send({ email, password }).expect(200);
    const second = `Bearer ${login.body.accessToken as string}`;
    await http().get('/v1/auth/me').set('Authorization', second).expect(200);
    await prisma.user.update({ where: { id: first.userId }, data: { status: 'SUSPENDED' } });
    const suspended = await http().get('/v1/auth/me').set('Authorization', second).expect(403);
    expect(suspended.body.code).toBe('ACCOUNT_SUSPENDED');
  });

  it('counts wrong codes sent in parallel, so they cannot get past 5 tries', async () => {
    const email = `parallel.${run}@example.my`;
    const { userId } = await signUpPoster(email);
    await http().post('/v1/auth/password/forgot').send({ email }).expect(202);
    const code = mailer.lastCode(email);
    const wrong = code === '000000' ? '000001' : '000000';

    // Called directly, so the 12 checks really overlap: every one reads before any one writes.
    const codes = app.get(AuthCodesService);
    const results = await Promise.all(Array.from({ length: 12 }, () => codes.check('reset', userId, wrong)));
    expect(results.filter((r) => r === 'invalid').length).toBeLessThanOrEqual(4);
    expect(await codes.check('reset', userId, code)).toBe('expired');
  });

  it('sends at most 10 password reset codes to one account a day', async () => {
    const email = `daily.${run}@example.my`;
    const { userId } = await signUpPoster(email);
    const redis = app.get<Redis>(REDIS);
    for (let i = 0; i < 12; i++) {
      // Skip the 60-second wait between codes; the daily count is what is tested.
      await redis.del(`auth:code:reset:${userId}:cooldown`);
      await http().post('/v1/auth/password/forgot').send({ email }).expect(202);
    }
    expect(mailer.sent.filter((m) => m.to === email)).toHaveLength(10);
  });
});
