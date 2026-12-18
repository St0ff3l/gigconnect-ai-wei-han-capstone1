import { Inject, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { randomUUID } from 'node:crypto';
import { Redis } from 'ioredis';
import type { UserRole } from '../../../generated/prisma/enums.js';
import { REDIS } from '../../../platform/redis/redis.module.js';
import { ACCESS_TOKEN_TTL_SECONDS, REFRESH_REUSE_GRACE_SECONDS, REFRESH_TOKEN_TTL_SECONDS } from './auth.constants.js';

/**
 * Marks a refresh token spent and keeps what it was exchanged for, in one step. Returns 1 when
 * this call spent it, the stored exchange when it was spent moments ago, and nil after that.
 */
const ROTATE = `
if redis.call('SET', KEYS[1], '1', 'EX', ARGV[1], 'NX') then
  redis.call('SET', KEYS[2], ARGV[2], 'EX', ARGV[3])
  return 1
end
return redis.call('GET', KEYS[2])
`;

export interface AccessClaims {
  sub: string;
  role: UserRole;
  /** users.session_version when issued; the guard refuses the token once it is raised. */
  ver: number;
  typ: 'access';
}

export interface RefreshClaims {
  sub: string;
  /** users.session_version when issued; raising it signs the user out everywhere. */
  ver: number;
  jti: string;
  exp: number;
  typ: 'refresh';
}

/** Short access tokens and one-use refresh tokens (rotated on every refresh, NFR-05). */
@Injectable()
export class TokensService {
  private readonly accessSecret: string;
  private readonly refreshSecret: string;

  constructor(
    private readonly jwt: JwtService,
    @Inject(REDIS) private readonly redis: Redis,
    config: ConfigService,
  ) {
    this.accessSecret = config.getOrThrow<string>('JWT_ACCESS_SECRET');
    this.refreshSecret = config.getOrThrow<string>('JWT_REFRESH_SECRET');
  }

  async issue(user: { id: string; role: UserRole; sessionVersion: number }) {
    const [accessToken, refreshToken] = await Promise.all([
      this.jwt.signAsync({ sub: user.id, role: user.role, ver: user.sessionVersion, typ: 'access' } satisfies AccessClaims, {
        secret: this.accessSecret,
        expiresIn: ACCESS_TOKEN_TTL_SECONDS,
      }),
      this.jwt.signAsync(
        { sub: user.id, ver: user.sessionVersion, typ: 'refresh' },
        { secret: this.refreshSecret, expiresIn: REFRESH_TOKEN_TTL_SECONDS, jwtid: randomUUID() },
      ),
    ]);
    return { accessToken, refreshToken };
  }

  /** Throws when the token is invalid or expired. */
  async verifyAccess(token: string): Promise<AccessClaims> {
    const claims = await this.jwt.verifyAsync<AccessClaims>(token, { secret: this.accessSecret });
    if (claims.typ !== 'access') throw new Error('not an access token');
    return claims;
  }

  /** Throws when the token is invalid or expired. */
  async verifyRefresh(token: string): Promise<RefreshClaims> {
    const claims = await this.jwt.verifyAsync<RefreshClaims>(token, { secret: this.refreshSecret });
    if (claims.typ !== 'refresh' || !claims.jti) throw new Error('not a refresh token');
    return claims;
  }

  /**
   * Marks a refresh token as spent (the Redis denylist in C4 L2). Returns false when it was
   * already spent, which means it is being replayed.
   */
  async spend(claims: RefreshClaims): Promise<boolean> {
    return (await this.redis.set(this.spentKey(claims), '1', 'EX', this.ttlOf(claims), 'NX')) === 'OK';
  }

  /**
   * Spends a refresh token in exchange for `exchange` (the new session, serialised). Returns
   * 'first' when this call spent it; the earlier exchange when the token was spent less than
   * REFRESH_REUSE_GRACE_SECONDS ago; 'replayed' after that, which means it may be stolen.
   */
  async rotate(claims: RefreshClaims, exchange: string): Promise<'first' | 'replayed' | { earlier: string }> {
    const result = (await this.redis.eval(
      ROTATE,
      2,
      this.spentKey(claims),
      `auth:refresh:rotation:${claims.jti}`,
      this.ttlOf(claims),
      exchange,
      REFRESH_REUSE_GRACE_SECONDS,
    )) as number | string | null;
    if (result === 1) return 'first';
    return typeof result === 'string' ? { earlier: result } : 'replayed';
  }

  private spentKey(claims: RefreshClaims): string {
    return `auth:refresh:spent:${claims.jti}`;
  }

  private ttlOf(claims: RefreshClaims): number {
    return Math.max(claims.exp - Math.floor(Date.now() / 1000), 1);
  }
}
