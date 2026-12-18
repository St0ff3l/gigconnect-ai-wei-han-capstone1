import { Body, Controller, Get, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiCreatedResponse, ApiNoContentResponse, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { LIMITS, RateLimited } from '../../platform/http/rate-limit.js';
import { AccessTokenGuard, CurrentUser, type AuthUser } from '../identity/auth/access-token.guard.js';
import { ComplianceService } from './compliance.service.js';
import {
  ComplianceRequestDto,
  ComplianceTokenDto,
  CreateDocumentUploadDto,
  DecideComplianceDto,
  DocumentUploadDto,
  RequestHumanReviewDto,
  SubmitSsmDto,
  SubmitVerificationDto,
  VerificationSummaryDto,
} from './dto/verification.dto.js';
import { VerificationService } from './verification.service.js';

@ApiTags('verification')
@Controller('verification')
export class VerificationController {
  constructor(
    private readonly verification: VerificationService,
    private readonly compliance: ComplianceService,
  ) {}

  /** Screens 04, 05, 19 and 31: where each check stands. */
  @Get()
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOkResponse({ type: VerificationSummaryDto })
  getVerification(@CurrentUser() user: AuthUser): Promise<VerificationSummaryDto> {
    return this.verification.summary(user.id);
  }

  /** Returns a pre-signed URL; the app PUTs the photo straight to the private bucket (ADR-08). */
  @Post('documents')
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiCreatedResponse({ type: DocumentUploadDto })
  createDocumentUpload(@CurrentUser() user: AuthUser, @Body() dto: CreateDocumentUploadDto): Promise<DocumentUploadDto> {
    return this.verification.createDocumentUpload(user.id, dto);
  }

  /** "Submit for verification" (FR-03, FR-04). */
  @Post('submit')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOkResponse({ type: VerificationSummaryDto })
  submitVerification(@CurrentUser() user: AuthUser, @Body() dto: SubmitVerificationDto): Promise<VerificationSummaryDto> {
    return this.verification.submit(user.id, dto);
  }

  /** Screen 19: a business poster's optional SSM number and certificate (FR-04). */
  @Post('ssm')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOkResponse({ type: VerificationSummaryDto })
  submitSsm(@CurrentUser() user: AuthUser, @Body() dto: SubmitSsmDto): Promise<VerificationSummaryDto> {
    return this.verification.submitSsm(user.id, dto);
  }

  /** After 3 rejected tries: ask once for an Admin to look (ADR-14). */
  @Post('human-review')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOkResponse({ type: VerificationSummaryDto })
  requestHumanReview(@CurrentUser() user: AuthUser, @Body() dto: RequestHumanReviewDto): Promise<VerificationSummaryDto> {
    return this.verification.requestHumanReview(user.id, dto.type);
  }

  /** The University International Office opens its one-time link (FR-05). No login: the token is the key. */
  @Post('compliance/look-up')
  @RateLimited(LIMITS.complianceLink)
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: ComplianceRequestDto })
  lookUpCompliance(@Body() dto: ComplianceTokenDto): Promise<ComplianceRequestDto> {
    return this.compliance.lookUp(dto.token);
  }

  @Post('compliance/decide')
  @RateLimited(LIMITS.complianceLink)
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  decideCompliance(@Body() dto: DecideComplianceDto): Promise<void> {
    return this.compliance.decide(dto.token, dto.decision);
  }
}
