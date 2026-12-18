import { Body, Controller, Get, HttpCode, HttpStatus, Post, Req, Res, UseGuards } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  ApiAcceptedResponse,
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiHeader,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiTags,
} from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { LIMITS, RateLimited } from '../../../platform/http/rate-limit.js';
import { AccessTokenGuard, CurrentUser, type AuthUser } from './access-token.guard.js';
import { AuthService, type Session } from './auth.service.js';
import { REFRESH_COOKIE, REFRESH_COOKIE_PATH, REFRESH_TOKEN_TTL_SECONDS } from './auth.constants.js';
import {
  AuthSessionDto,
  ForgotPasswordDto,
  LogInDto,
  PosterSignUpDto,
  RefreshDto,
  ResetPasswordDto,
  StudentSignUpDto,
  UserDto,
  VerifyCodeDto,
} from './dto/auth.dto.js';

/**
 * The web app sends `X-Client: web`; it then gets the refresh token as an httpOnly cookie
 * instead of in the body (ADR-13). Mobile apps keep it in secure storage.
 */
const WEB_CLIENT_HEADER = { name: 'X-Client', required: false, description: '"web" for the browser app' };

@ApiTags('identity')
@ApiHeader(WEB_CLIENT_HEADER)
@Controller('auth')
export class AuthController {
  private readonly secureCookie: boolean;

  constructor(
    private readonly auth: AuthService,
    config: ConfigService,
  ) {
    this.secureCookie = config.get<string>('COOKIE_SECURE') === 'true';
  }

  /** Screen 03 (FR-01). Sends the email code (FR-02). */
  @Post('sign-up/student')
  @RateLimited(LIMITS.signUp)
  @ApiCreatedResponse({ type: AuthSessionDto })
  async signUpStudent(@Body() dto: StudentSignUpDto, @Req() req: Request, @Res({ passthrough: true }) res: Response) {
    return this.respond(req, res, await this.auth.signUpStudent(dto));
  }

  /** Screen 18 (FR-01). */
  @Post('sign-up/poster')
  @RateLimited(LIMITS.signUp)
  @ApiCreatedResponse({ type: AuthSessionDto })
  async signUpPoster(@Body() dto: PosterSignUpDto, @Req() req: Request, @Res({ passthrough: true }) res: Response) {
    return this.respond(req, res, await this.auth.signUpPoster(dto));
  }

  /** Screens 30 and 30b (FR-02). */
  @Post('log-in')
  @RateLimited(LIMITS.logIn)
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: AuthSessionDto })
  async logIn(@Body() dto: LogInDto, @Req() req: Request, @Res({ passthrough: true }) res: Response) {
    return this.respond(req, res, await this.auth.logIn(dto));
  }

  @Post('refresh')
  @RateLimited(LIMITS.refresh)
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: AuthSessionDto })
  async refresh(@Body() dto: RefreshDto, @Req() req: Request, @Res({ passthrough: true }) res: Response) {
    return this.respond(req, res, await this.auth.refresh(this.refreshTokenOf(req, dto)));
  }

  @Post('log-out')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  async logOut(@Body() dto: RefreshDto, @Req() req: Request, @Res({ passthrough: true }) res: Response) {
    await this.auth.logOut(this.refreshTokenOf(req, dto));
    res.clearCookie(REFRESH_COOKIE, { path: REFRESH_COOKIE_PATH });
  }

  @Get('me')
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOkResponse({ type: UserDto })
  me(@CurrentUser() user: AuthUser): Promise<UserDto> {
    return this.auth.me(user.id);
  }

  @Post('email/verify')
  @RateLimited(LIMITS.emailCode)
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOkResponse({ type: UserDto })
  verifyEmail(@CurrentUser() user: AuthUser, @Body() dto: VerifyCodeDto): Promise<UserDto> {
    return this.auth.verifyEmail(user.id, dto.code);
  }

  @Post('email/resend')
  @RateLimited(LIMITS.emailCode)
  @HttpCode(HttpStatus.ACCEPTED)
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiAcceptedResponse()
  resendEmailCode(@CurrentUser() user: AuthUser): Promise<void> {
    return this.auth.resendEmailCode(user.id);
  }

  @Post('password/forgot')
  @RateLimited(LIMITS.forgotPassword)
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiAcceptedResponse({ description: 'Always 202, whether or not the email has an account' })
  forgotPassword(@Body() dto: ForgotPasswordDto): Promise<void> {
    return this.auth.forgotPassword(dto.email);
  }

  @Post('password/reset')
  @RateLimited(LIMITS.resetPassword)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  resetPassword(@Body() dto: ResetPasswordDto): Promise<void> {
    return this.auth.resetPassword(dto);
  }

  private isWeb(req: Request): boolean {
    return req.headers['x-client'] === 'web';
  }

  /** Web reads the cookie only together with the X-Client header, which a cross-site form cannot send. */
  private refreshTokenOf(req: Request, dto: RefreshDto): string | undefined {
    if (this.isWeb(req)) return (req.cookies as Record<string, string> | undefined)?.[REFRESH_COOKIE];
    return dto.refreshToken;
  }

  private respond(req: Request, res: Response, session: Session): AuthSessionDto {
    if (!this.isWeb(req)) return session;
    res.cookie(REFRESH_COOKIE, session.refreshToken, {
      httpOnly: true,
      secure: this.secureCookie,
      sameSite: 'strict',
      path: REFRESH_COOKIE_PATH,
      maxAge: REFRESH_TOKEN_TTL_SECONDS * 1000,
    });
    const { refreshToken: _omitted, ...rest } = session;
    return rest;
  }
}
