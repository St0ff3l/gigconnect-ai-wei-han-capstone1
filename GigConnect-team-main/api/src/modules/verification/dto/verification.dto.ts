import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { Equals, IsIn, IsInt, IsOptional, IsString, IsUUID, Length, Matches, Max, MaxLength, Min } from 'class-validator';
import {
  DocumentKind,
  VerificationReviewer,
  VerificationStatus,
  VerificationType,
} from '../../../generated/prisma/enums.js';
import { CHECK_RESULTS, VERIFICATION_CHECKS } from '../providers/ekyc-provider.js';
import { CERTIFICATE_CONTENT_TYPES, MAX_UPLOAD_BYTES, SSM_NUMBER_PATTERN } from '../verification.constants.js';

const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);

export const VerificationItemStatus = { NOT_STARTED: 'NOT_STARTED', ...VerificationStatus } as const;
export const ComplianceDecision = { CONFIRM: 'CONFIRM', CANNOT_CONFIRM: 'CANNOT_CONFIRM' } as const;
export type ComplianceDecision = (typeof ComplianceDecision)[keyof typeof ComplianceDecision];

export class CreateDocumentUploadDto {
  @ApiProperty({ enum: DocumentKind, enumName: 'DocumentKind' })
  @IsIn(Object.values(DocumentKind))
  kind!: DocumentKind;

  @ApiProperty({ enum: CERTIFICATE_CONTENT_TYPES, enumName: 'DocumentContentType', description: 'JPEG or PNG; an SSM certificate may also be a PDF' })
  @IsIn(CERTIFICATE_CONTENT_TYPES)
  contentType!: string;

  @ApiProperty({ type: 'integer', minimum: 1, maximum: MAX_UPLOAD_BYTES, description: 'Exact size of the file in bytes (up to 10 MB)' })
  @IsInt()
  @Min(1)
  @Max(MAX_UPLOAD_BYTES)
  sizeBytes!: number;

  @ApiPropertyOptional({ example: 'student-card.jpg' })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @MaxLength(255)
  fileName?: string;
}

export class DocumentUploadDto {
  @ApiProperty({ format: 'uuid' }) documentId!: string;
  @ApiProperty({ description: 'PUT the file here, with exactly `headers`. Expires in 5 minutes (NFR-06).' })
  uploadUrl!: string;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  headers!: Record<string, string>;
  @ApiProperty({ format: 'date-time' }) expiresAt!: string;
}

export class SubmitVerificationDto {
  @ApiProperty({ format: 'uuid', description: 'The student ID card (students) or the ID card (posters)' })
  @IsUUID()
  idDocumentId!: string;

  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  selfieDocumentId!: string;

  @ApiProperty({ description: 'Must be true: explicit consent to compare the selfie with the ID photo (NFR-06)' })
  @Equals(true, { message: 'you must agree to the selfie check' })
  biometricConsent!: boolean;
}

export class SubmitSsmDto {
  @ApiProperty({ example: '202301012345', description: '12 digits' })
  @Transform(trim)
  @Matches(SSM_NUMBER_PATTERN, { message: 'ssmNumber must be 12 digits' })
  ssmNumber!: string;

  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  certificateDocumentId!: string;
}

export class RequestHumanReviewDto {
  @ApiProperty({ enum: VerificationType, enumName: 'VerificationType' })
  @IsIn(Object.values(VerificationType))
  type!: VerificationType;
}

export class VerificationCheckDto {
  @ApiProperty({ enum: VERIFICATION_CHECKS, enumName: 'VerificationCheckName' })
  check!: (typeof VERIFICATION_CHECKS)[number];
  @ApiProperty({ enum: CHECK_RESULTS, enumName: 'VerificationCheckResult' })
  result!: (typeof CHECK_RESULTS)[number];
}

export class VerificationItemDto {
  @ApiProperty({ enum: VerificationType, enumName: 'VerificationType' }) type!: VerificationType;
  @ApiProperty({ description: 'False for SSM, which only adds the "SSM verified" badge' }) isRequired!: boolean;
  @ApiProperty({ enum: VerificationItemStatus, enumName: 'VerificationItemStatus' })
  status!: keyof typeof VerificationItemStatus;
  @ApiPropertyOptional({
    enum: VerificationReviewer,
    enumName: 'VerificationReviewer',
    nullable: true,
    description: 'Who an open case is waiting for',
  })
  waitingOn!: VerificationReviewer | null;
  @ApiPropertyOptional({ type: String, nullable: true, description: 'Why the last try was rejected' })
  reason!: string | null;
  @ApiProperty({ type: [VerificationCheckDto] }) checks!: VerificationCheckDto[];
  @ApiProperty({ type: 'integer', description: 'Automatic tries left (3 to start with)' }) attemptsLeft!: number;
  @ApiProperty({ description: 'True when the tries are used up and no human review was asked for yet' })
  canRequestHumanReview!: boolean;
  @ApiPropertyOptional({ type: String, format: 'date-time', nullable: true }) validUntil!: string | null;
}

export class VerificationSummaryDto {
  @ApiProperty({ description: 'Students: may apply (BR-01). Posters: may publish (BR-02).' }) verified!: boolean;
  @ApiProperty({ type: [VerificationItemDto] }) items!: VerificationItemDto[];
}

export class ComplianceTokenDto {
  @ApiProperty({ description: 'The token from the emailed link' })
  @IsString()
  @Length(1, 200)
  token!: string;
}

export class ComplianceRequestDto {
  @ApiProperty() studentName!: string;
  @ApiProperty() studentEmail!: string;
  @ApiProperty() universityName!: string;
  @ApiProperty({ format: 'date-time' }) expiresAt!: string;
}

export class DecideComplianceDto extends ComplianceTokenDto {
  @ApiProperty({ enum: ComplianceDecision, enumName: 'ComplianceDecision' })
  @IsIn(Object.values(ComplianceDecision))
  decision!: ComplianceDecision;
}
