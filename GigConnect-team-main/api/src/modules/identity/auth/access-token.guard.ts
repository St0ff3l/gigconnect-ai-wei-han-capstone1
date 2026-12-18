import { CanActivate, ExecutionContext, HttpStatus, Injectable, createParamDecorator } from '@nestjs/common';
import type { Request } from 'express';
import { UserStatus, type UserRole } from '../../../generated/prisma/enums.js';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';
import { authError } from './auth-error.js';
import { TokensService } from './tokens.service.js';

export interface AuthUser {
  id: string;
  role: UserRole;
}

type AuthedRequest = Request & { user?: AuthUser };

/**
 * Requires `Authorization: Bearer <access token>` and puts the user on the request.
 *
 * The token proves who signed in; the database says whether that still counts (NFR-05). A
 * password reset, a replayed refresh token or a suspension takes effect on the next request,
 * not when the 15-minute token runs out, and the role comes from the database, so an Admin
 * whose role is removed loses it at once.
 */
@Injectable()
export class AccessTokenGuard implements CanActivate {
  constructor(
    private readonly tokens: TokensService,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const req = context.switchToHttp().getRequest<AuthedRequest>();
    const [scheme, token] = (req.headers.authorization ?? '').split(' ');
    const claims = scheme === 'Bearer' && token ? await this.tokens.verifyAccess(token).catch(() => null) : null;
    if (!claims) throw authError(HttpStatus.UNAUTHORIZED, 'UNAUTHENTICATED', 'Please log in.');

    const user = await this.prisma.user.findUnique({
      where: { id: claims.sub },
      select: { role: true, status: true, sessionVersion: true },
    });
    // A token from before this check has no `ver`, so it counts as signed out.
    if (!user || user.sessionVersion !== claims.ver) {
      throw authError(HttpStatus.UNAUTHORIZED, 'SESSION_EXPIRED', 'Please log in again.');
    }
    if (user.status !== UserStatus.ACTIVE) {
      throw authError(HttpStatus.FORBIDDEN, 'ACCOUNT_SUSPENDED', 'This account is suspended.');
    }
    req.user = { id: claims.sub, role: user.role };
    return true;
  }
}

export const CurrentUser = createParamDecorator(
  (_: unknown, context: ExecutionContext): AuthUser => context.switchToHttp().getRequest<AuthedRequest>().user!,
);
