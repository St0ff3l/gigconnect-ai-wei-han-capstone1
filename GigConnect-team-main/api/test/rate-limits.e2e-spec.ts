import { INestApplication } from '@nestjs/common';
import { Redis } from 'ioredis';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { REDIS } from '../src/platform/redis/redis.module.js';
import { createTestApp } from './support/test-app.js';

describe('Rate limits and security headers (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    ({ app } = await createTestApp());
    const redis = app.get<Redis>(REDIS);
    const keys = await redis.keys('ratelimit:*');
    if (keys.length > 0) await redis.del(...keys);
    process.env.RATE_LIMITS = 'on';
  });

  afterAll(async () => {
    delete process.env.RATE_LIMITS;
    await app.close();
  });

  const http = () => request(app.getHttpServer());

  it('answers 429 after 10 password reset requests from one address in an hour', async () => {
    for (let i = 0; i < 10; i++) {
      await http().post('/v1/auth/password/forgot').send({ email: `nobody.${i}@example.my` }).expect(202);
    }
    const res = await http().post('/v1/auth/password/forgot').send({ email: 'nobody.10@example.my' }).expect(429);
    expect(res.body.code).toBe('RATE_LIMITED');
    expect(res.body.retryAfterSeconds).toBeGreaterThan(0);
  });

  it('counts each route on its own', async () => {
    await http().post('/v1/auth/log-in').send({ email: 'nobody@example.my', password: 'wrong-password' }).expect(401);
  });

  it('sends security headers and hides the framework', async () => {
    const res = await http().get('/health');
    expect(res.headers['x-content-type-options']).toBe('nosniff');
    expect(res.headers['x-frame-options']).toBe('DENY');
    expect(res.headers['referrer-policy']).toBe('no-referrer');
    expect(res.headers['x-powered-by']).toBeUndefined();
  });
});
