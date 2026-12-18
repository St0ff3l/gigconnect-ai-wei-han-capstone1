import { Inject, Injectable } from '@nestjs/common';
import { createHash, randomInt, timingSafeEqual } from 'node:crypto';
import { Redis } from 'ioredis';
import { REDIS } from '../../../platform/redis/redis.module.js';
import {
  CODE_MAX_ATTEMPTS,
  CODE_RESEND_SECONDS,
  CODE_SENDS_PER_DAY,
  CODE_SENDS_WINDOW_SECONDS,
  CODE_TTL_SECONDS,
} from './auth.constants.js';

export type CodePurpose = 'email' | 'reset';
export type CodeCheck = 'ok' | 'invalid' | 'expired';

const hash = (code: string) => createHash('sha256').update(code).digest();

/** One-time 6-digit codes in Redis. Only a hash of the code is stored. */
@Injectable()
export class AuthCodesService {
  constructor(@Inject(REDIS) private readonly redis: Redis) {}

  /** A new code, or how long to wait: 60 s between codes, and at most 10 a day. */
  async issue(purpose: CodePurpose, userId: string): Promise<{ code: string } | { retryAfterSeconds: number }> {
    const cooldown = `${this.key(purpose, userId)}:cooldown`;
    if (!(await this.redis.set(cooldown, '1', 'EX', CODE_RESEND_SECONDS, 'NX'))) {
      return { retryAfterSeconds: Math.max(await this.redis.ttl(cooldown), 1) };
    }
    const sent = `${this.key(purpose, userId)}:sent`;
    const sends = await this.redis.incr(sent);
    if (sends === 1) await this.redis.expire(sent, CODE_SENDS_WINDOW_SECONDS);
    if (sends > CODE_SENDS_PER_DAY) {
      return { retryAfterSeconds: Math.max(await this.redis.ttl(sent), 1) };
    }
    const code = randomInt(0, 1_000_000).toString().padStart(6, '0');
    await this.redis
      .multi()
      .set(this.key(purpose, userId), JSON.stringify({ hash: hash(code).toString('hex') }), 'EX', CODE_TTL_SECONDS)
      .del(this.attemptsKey(purpose, userId))
      .exec();
    return { code };
  }

  /**
   * 'expired' also covers "no code" and "too many wrong tries" (the code is then deleted). Each
   * try is counted with one atomic increment before the comparison, so tries sent in parallel
   * cannot get past the limit of 5.
   */
  async check(purpose: CodePurpose, userId: string, code: string): Promise<CodeCheck> {
    const key = this.key(purpose, userId);
    const attemptsKey = this.attemptsKey(purpose, userId);
    const raw = await this.redis.get(key);
    if (!raw) return 'expired';
    const attempts = await this.redis.incr(attemptsKey);
    if (attempts === 1) await this.redis.expire(attemptsKey, CODE_TTL_SECONDS);
    if (attempts > CODE_MAX_ATTEMPTS) {
      await this.redis.del(key, attemptsKey);
      return 'expired';
    }
    const stored = JSON.parse(raw) as { hash: string };
    if (timingSafeEqual(Buffer.from(stored.hash, 'hex'), hash(code))) {
      await this.redis.del(key, attemptsKey);
      return 'ok';
    }
    if (attempts >= CODE_MAX_ATTEMPTS) {
      await this.redis.del(key, attemptsKey);
      return 'expired';
    }
    return 'invalid';
  }

  private attemptsKey(purpose: CodePurpose, userId: string): string {
    return `${this.key(purpose, userId)}:attempts`;
  }

  private key(purpose: CodePurpose, userId: string): string {
    return `auth:code:${purpose}:${userId}`;
  }
}
