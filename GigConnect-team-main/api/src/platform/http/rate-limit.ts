import { CanActivate, ExecutionContext, HttpStatus, Inject, Injectable, SetMetadata, UseGuards, applyDecorators } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { Redis } from 'ioredis';
import { isIPv6 } from 'node:net';
import { REDIS } from '../redis/redis.module.js';
import { apiError } from './api-error.js';

/** At most `limit` requests per client address in `windowSeconds`, counted in Redis across API instances. */
export interface RateLimit {
  /** Names the counter, so two routes can share one. */
  name: string;
  limit: number;
  windowSeconds: number;
}

const RATE_LIMITS = Symbol('RATE_LIMITS');

/**
 * Limits per client address on the routes anyone can call without an account, where the
 * per-account limits (login lock, code cooldown) do not reach. Values are proposed, and set
 * high enough for many students behind one campus address.
 */
export const LIMITS = {
  signUp: { name: 'sign-up', limit: 30, windowSeconds: 60 * 60 },
  logIn: { name: 'log-in', limit: 60, windowSeconds: 15 * 60 },
  refresh: { name: 'refresh', limit: 120, windowSeconds: 15 * 60 },
  forgotPassword: { name: 'password-forgot', limit: 10, windowSeconds: 60 * 60 },
  resetPassword: { name: 'password-reset', limit: 20, windowSeconds: 15 * 60 },
  emailCode: { name: 'email-code', limit: 30, windowSeconds: 15 * 60 },
  complianceLink: { name: 'compliance-link', limit: 30, windowSeconds: 15 * 60 },
} satisfies Record<string, RateLimit>;

/** Counts each request against the limit before the route runs; over it, 429 `RATE_LIMITED`. */
export const RateLimited = (limit: RateLimit) => applyDecorators(SetMetadata(RATE_LIMITS, limit), UseGuards(RateLimitGuard));

@Injectable()
export class RateLimitGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const limit = this.reflector.get<RateLimit | undefined>(RATE_LIMITS, context.getHandler());
    if (!limit || !enabled()) return true;
    // Behind a proxy, set TRUST_PROXY so req.ip is the client and not the proxy (configure-app.ts).
    const client = clientBucket(context.switchToHttp().getRequest<Request>().ip);
    const key = `ratelimit:${limit.name}:${client}`;
    const count = await this.redis.incr(key);
    if (count === 1) await this.redis.expire(key, limit.windowSeconds);
    if (count > limit.limit) {
      throw apiError(HttpStatus.TOO_MANY_REQUESTS, 'RATE_LIMITED', 'Too many requests. Try again in a few minutes.', {
        retryAfterSeconds: Math.max(await this.redis.ttl(key), 1),
      });
    }
    return true;
  }
}

/** On, except in the test run, where many accounts come from one address; RATE_LIMITS="off" or "on" overrides. */
function enabled(): boolean {
  const setting = process.env.RATE_LIMITS;
  if (setting === 'off') return false;
  if (setting === 'on') return true;
  return process.env.NODE_ENV !== 'test';
}

/**
 * What one client is, for counting. An IPv4 address is one client. An IPv6 client is usually
 * given a whole /64 block (2^64 addresses), so counting single IPv6 addresses would let one
 * client spread its requests over as many addresses as it likes; the /64 is counted instead.
 */
export function clientBucket(ip: string | undefined): string {
  if (!ip) return 'unknown';
  const address = ip.split('%')[0];
  // An IPv4 client seen through an IPv6 socket (::ffff:203.0.113.7) is an IPv4 client.
  const mapped = /^::ffff:(\d{1,3}(?:\.\d{1,3}){3})$/i.exec(address);
  if (mapped) return mapped[1];
  if (!isIPv6(address)) return address;
  return `${expandIPv6(address).slice(0, 4).join(':')}::/64`;
}

/** The eight groups of an IPv6 address, without leading zeros ("2001:db8::1" → 2001, db8, 0, …, 1). */
function expandIPv6(address: string): string[] {
  const toGroups = (part: string): string[] => {
    if (part === '') return [];
    return part.split(':').flatMap((group) => {
      if (!group.includes('.')) return [group];
      // An IPv4 tail (64:ff9b::192.0.2.1) is two groups.
      const [a, b, c, d] = group.split('.').map(Number);
      return [((a << 8) | b).toString(16), ((c << 8) | d).toString(16)];
    });
  };
  const [head, tail] = address.split('::');
  const left = toGroups(head);
  const right = tail === undefined ? [] : toGroups(tail);
  const zeros = Array<string>(8 - left.length - right.length).fill('0');
  return [...left, ...zeros, ...right].map((group) => parseInt(group, 16).toString(16));
}
