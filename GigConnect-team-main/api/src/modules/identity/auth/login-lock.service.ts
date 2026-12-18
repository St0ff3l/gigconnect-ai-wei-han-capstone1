import { Inject, Injectable } from '@nestjs/common';
import { Redis } from 'ioredis';
import { REDIS } from '../../../platform/redis/redis.module.js';
import { LOGIN_LOCK_SECONDS, LOGIN_MAX_FAILURES } from './auth.constants.js';

/** Counts wrong passwords per email (known or not, so the lock reveals nothing). */
@Injectable()
export class LoginLockService {
  constructor(@Inject(REDIS) private readonly redis: Redis) {}

  /** Seconds until the lock ends; 0 when not locked. */
  async lockedFor(email: string): Promise<number> {
    return Math.max(await this.redis.ttl(this.lockKey(email)), 0);
  }

  async recordFailure(email: string): Promise<{ attemptsLeft: number; lockedFor: number }> {
    const failures = await this.redis.incr(this.failKey(email));
    if (failures === 1) await this.redis.expire(this.failKey(email), LOGIN_LOCK_SECONDS);
    if (failures >= LOGIN_MAX_FAILURES) {
      await this.redis.multi().set(this.lockKey(email), '1', 'EX', LOGIN_LOCK_SECONDS).del(this.failKey(email)).exec();
      return { attemptsLeft: 0, lockedFor: LOGIN_LOCK_SECONDS };
    }
    return { attemptsLeft: LOGIN_MAX_FAILURES - failures, lockedFor: 0 };
  }

  async clear(email: string): Promise<void> {
    await this.redis.del(this.failKey(email), this.lockKey(email));
  }

  private failKey(email: string): string {
    return `auth:login:fail:${email}`;
  }

  private lockKey(email: string): string {
    return `auth:login:lock:${email}`;
  }
}
