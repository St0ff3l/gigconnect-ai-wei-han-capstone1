import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as argon2 from 'argon2';
import { Prisma, type User } from '../../../generated/prisma/client.js';
import { AccountType, ConsentPurpose } from '../../../generated/prisma/enums.js';
import { Mailer } from '../../../platform/mail/mailer.js';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';
import { emailMatchesDomains } from '../universities/email-domain.js';
import { AuthCodesService, type CodePurpose } from './auth-codes.service.js';
import { authError } from './auth-error.js';
import { ACCESS_TOKEN_TTL_SECONDS, CODE_TTL_SECONDS } from './auth.constants.js';
import type {
  LogInDto,
  PosterSignUpDto,
  ResetPasswordDto,
  StudentSignUpDto,
  UserDto,
} from './dto/auth.dto.js';
import { LoginLockService } from './login-lock.service.js';
import { TokensService } from './tokens.service.js';

export interface Session {
  accessToken: string;
  accessTokenExpiresIn: number;
  refreshToken: string;
  user: UserDto;
}

const STUDENT_TYPES: AccountType[] = [AccountType.LOCAL_STUDENT, AccountType.INTERNATIONAL_STUDENT];

// Argon2id (NFR-05).
const hashPassword = (password: string) => argon2.hash(password, { type: argon2.argon2id });

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);
  private readonly policyVersion: string;
  /** Verified against when the email is unknown, so both cases take the same time. */
  private dummyHash?: Promise<string>;

  constructor(
    private readonly prisma: PrismaService,
    private readonly tokens: TokensService,
    private readonly codes: AuthCodesService,
    private readonly lock: LoginLockService,
    private readonly mailer: Mailer,
    config: ConfigService,
  ) {
    this.policyVersion = config.getOrThrow<string>('POLICY_VERSION');
  }

  async signUpStudent(dto: StudentSignUpDto): Promise<Session> {
    const university = await this.prisma.university.findUnique({ where: { id: dto.universityId } });
    if (!university) {
      throw authError(HttpStatus.BAD_REQUEST, 'UNKNOWN_UNIVERSITY', 'Choose your university from the list.');
    }
    if (!emailMatchesDomains(dto.email, university.emailDomains)) {
      throw authError(HttpStatus.BAD_REQUEST, 'EMAIL_NOT_UNIVERSITY', `Use your ${university.name} email address.`);
    }
    const user = await this.createUser(dto, {
      accountType: dto.isInternational ? AccountType.INTERNATIONAL_STUDENT : AccountType.LOCAL_STUDENT,
      studentProfile: { create: { universityId: university.id } },
    });
    await this.sendCode('email', user);
    return this.session(user);
  }

  async signUpPoster(dto: PosterSignUpDto): Promise<Session> {
    const user = await this.createUser(dto, {
      accountType: dto.businessName ? AccountType.BUSINESS_POSTER : AccountType.INDIVIDUAL_POSTER,
      posterProfile: { create: { businessName: dto.businessName ?? null } },
    });
    return this.session(user);
  }

  async logIn({ email, password }: LogInDto): Promise<Session> {
    const lockedFor = await this.lock.lockedFor(email);
    if (lockedFor > 0) throw this.lockedError(lockedFor);

    const user = await this.prisma.user.findUnique({ where: { email } });
    const valid = user
      ? await argon2.verify(user.passwordHash, password)
      : (await argon2.verify(await this.dummy(), password), false);

    if (!user || !valid) {
      const failure = await this.lock.recordFailure(email);
      if (failure.lockedFor > 0) throw this.lockedError(failure.lockedFor);
      throw authError(HttpStatus.UNAUTHORIZED, 'INVALID_CREDENTIALS', 'Email or password is incorrect.', {
        attemptsLeft: failure.attemptsLeft,
      });
    }
    this.assertActive(user);
    await this.lock.clear(email);
    return this.session(user);
  }

  async refresh(refreshToken: string | undefined): Promise<Session> {
    const claims = refreshToken ? await this.tokens.verifyRefresh(refreshToken).catch(() => null) : null;
    const user = claims ? await this.prisma.user.findUnique({ where: { id: claims.sub } }) : null;
    if (!claims || !user || user.sessionVersion !== claims.ver) {
      throw authError(HttpStatus.UNAUTHORIZED, 'SESSION_EXPIRED', 'Please log in again.');
    }
    this.assertActive(user);
    const session = await this.session(user);
    const rotation = await this.tokens.rotate(claims, JSON.stringify(session));
    if (rotation === 'first') return session;
    // The same token twice within seconds: two requests or two tabs refreshed together. Both
    // get the one new session, so neither signs the other out.
    if (rotation !== 'replayed') return JSON.parse(rotation.earlier) as Session;
    // A spent refresh token came back later: it may have been stolen. Sign out every device.
    await this.prisma.user.update({ where: { id: user.id }, data: { sessionVersion: { increment: 1 } } });
    this.logger.warn(`Refresh token reuse for user ${user.id}; all sessions revoked`);
    throw authError(HttpStatus.UNAUTHORIZED, 'SESSION_EXPIRED', 'Please log in again.');
  }

  async logOut(refreshToken: string | undefined): Promise<void> {
    const claims = refreshToken ? await this.tokens.verifyRefresh(refreshToken).catch(() => null) : null;
    if (claims) await this.tokens.spend(claims);
  }

  async me(userId: string): Promise<UserDto> {
    return this.toUserDto(await this.prisma.user.findUniqueOrThrow({ where: { id: userId } }));
  }

  /** FR-02: the student confirms the university email with the code sent at sign-up. */
  async verifyEmail(userId: string, code: string): Promise<UserDto> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    if (!this.needsEmailVerification(user)) {
      throw authError(HttpStatus.CONFLICT, 'EMAIL_ALREADY_CONFIRMED', 'Your email is already confirmed.');
    }
    this.assertCode(await this.codes.check('email', userId, code));
    return this.toUserDto(
      await this.prisma.user.update({ where: { id: userId }, data: { emailVerifiedAt: new Date() } }),
    );
  }

  async resendEmailCode(userId: string): Promise<void> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    if (!this.needsEmailVerification(user)) {
      throw authError(HttpStatus.CONFLICT, 'EMAIL_ALREADY_CONFIRMED', 'Your email is already confirmed.');
    }
    const sent = await this.sendCode('email', user);
    if ('retryAfterSeconds' in sent) {
      throw authError(HttpStatus.TOO_MANY_REQUESTS, 'RESEND_TOO_SOON', 'Wait a moment before asking for a new code.', {
        retryAfterSeconds: sent.retryAfterSeconds,
      });
    }
  }

  /** Always succeeds, so the answer does not reveal whether an account exists. */
  async forgotPassword(email: string): Promise<void> {
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (user) await this.sendCode('reset', user);
  }

  async resetPassword({ email, code, newPassword }: ResetPasswordDto): Promise<void> {
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) throw authError(HttpStatus.BAD_REQUEST, 'INVALID_CODE', 'That code is not right. Check it and try again.');
    this.assertCode(await this.codes.check('reset', user.id, code));
    await this.prisma.user.update({
      where: { id: user.id },
      // Signs the user out on every device.
      data: { passwordHash: await hashPassword(newPassword), sessionVersion: { increment: 1 } },
    });
    await this.lock.clear(email);
  }

  private async createUser(
    dto: StudentSignUpDto | PosterSignUpDto,
    extra: Pick<Prisma.UserCreateInput, 'accountType' | 'studentProfile' | 'posterProfile'>,
  ): Promise<User> {
    try {
      return await this.prisma.user.create({
        data: {
          email: dto.email,
          passwordHash: await hashPassword(dto.password),
          fullName: dto.fullName,
          phone: dto.phone,
          ...extra,
          // PDPA consent is recorded with the account, in the same transaction (FR-01, NFR-06).
          consents: { create: { purpose: ConsentPurpose.TERMS_AND_PRIVACY, policyVersion: this.policyVersion } },
        },
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw authError(HttpStatus.CONFLICT, 'EMAIL_TAKEN', 'An account with this email already exists. Log in instead.');
      }
      throw e;
    }
  }

  /** Sends a code by email. A mail failure is logged, not thrown: the user can ask again. */
  private async sendCode(purpose: CodePurpose, user: User) {
    const issued = await this.codes.issue(purpose, user.id);
    if ('code' in issued) {
      const minutes = CODE_TTL_SECONDS / 60;
      const message =
        purpose === 'email'
          ? { subject: 'Confirm your GigConnect email', text: `Your GigConnect code is ${issued.code}. It expires in ${minutes} minutes.` }
          : { subject: 'Reset your GigConnect password', text: `Your password reset code is ${issued.code}. It expires in ${minutes} minutes. If you did not ask for it, ignore this email.` };
      await this.mailer.send({ to: user.email, ...message }).catch((e: unknown) => {
        this.logger.error(`Could not send ${purpose} code to user ${user.id}: ${String(e)}`);
      });
    }
    return issued;
  }

  private assertCode(result: 'ok' | 'invalid' | 'expired'): void {
    if (result === 'invalid') {
      throw authError(HttpStatus.BAD_REQUEST, 'INVALID_CODE', 'That code is not right. Check it and try again.');
    }
    if (result === 'expired') {
      throw authError(HttpStatus.BAD_REQUEST, 'CODE_EXPIRED', 'This code has expired. Ask for a new one.');
    }
  }

  private assertActive(user: User): void {
    if (user.status !== 'ACTIVE') {
      throw authError(HttpStatus.FORBIDDEN, 'ACCOUNT_SUSPENDED', 'This account is suspended.');
    }
  }

  private lockedError(seconds: number) {
    const minutes = Math.ceil(seconds / 60);
    return authError(
      HttpStatus.TOO_MANY_REQUESTS,
      'LOGIN_LOCKED',
      `Too many attempts. Try again in ${minutes} minute${minutes === 1 ? '' : 's'}.`,
      { retryAfterSeconds: seconds },
    );
  }

  private needsEmailVerification(user: User): boolean {
    return STUDENT_TYPES.includes(user.accountType) && user.emailVerifiedAt === null;
  }

  private dummy(): Promise<string> {
    return (this.dummyHash ??= hashPassword('not-a-real-password'));
  }

  private toUserDto(user: User): UserDto {
    return {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      accountType: user.accountType,
      role: user.role,
      needsEmailVerification: this.needsEmailVerification(user),
    };
  }

  private async session(user: User): Promise<Session> {
    const { accessToken, refreshToken } = await this.tokens.issue(user);
    return { accessToken, accessTokenExpiresIn: ACCESS_TOKEN_TTL_SECONDS, refreshToken, user: this.toUserDto(user) };
  }
}
