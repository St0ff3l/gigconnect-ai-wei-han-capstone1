import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import { IsBoolean, IsDate, IsIn, IsInt, IsLatitude, IsLongitude, IsOptional, IsString, Length, Max, Min } from 'class-validator';
import { JobCategory, JobType } from '../../../generated/prisma/enums.js';
import { PAY_RATE_MAX_SEN } from '../jobs.constants.js';
import { DEFAULT_PAGE, DEFAULT_RADIUS_KM, MAX_PAGE, RADIUS_CHOICES_KM } from './browse.constants.js';

const toBool = ({ value }: { value: unknown }) => (value === 'true' ? true : value === 'false' ? false : value);
const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);

/** The list's filters (screen 32) and where the student is (browse-jobs minutes D3). */
export class BrowseJobsQueryDto {
  @ApiProperty({ example: 3.0757, description: "The student's position, from the phone or an area search" })
  @Type(() => Number)
  @IsLatitude()
  latitude!: number;

  @ApiProperty({ example: 101.5864 })
  @Type(() => Number)
  @IsLongitude()
  longitude!: number;

  @ApiPropertyOptional({ enum: RADIUS_CHOICES_KM, default: DEFAULT_RADIUS_KM, description: 'Distance filter in km' })
  @IsOptional()
  @Type(() => Number)
  @IsIn(RADIUS_CHOICES_KM)
  radiusKm?: number;

  @ApiPropertyOptional({ enum: JobCategory, enumName: 'JobCategory' })
  @IsOptional()
  @IsIn(Object.values(JobCategory))
  category?: JobCategory;

  @ApiPropertyOptional({ type: 'integer', minimum: 0, maximum: PAY_RATE_MAX_SEN, description: 'Pay per hour at least this, in sen' })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(PAY_RATE_MAX_SEN)
  minPayRateSen?: number;

  @ApiPropertyOptional({ format: 'date-time', description: 'Date filter (D9): the job starts at or after this. The app works out the day in Kuala Lumpur time' })
  @IsOptional()
  @Type(() => Date)
  @IsDate()
  startsFrom?: Date;

  @ApiPropertyOptional({ format: 'date-time', description: 'Date filter (D9): the job starts before this' })
  @IsOptional()
  @Type(() => Date)
  @IsDate()
  startsBefore?: Date;

  @ApiPropertyOptional({ minLength: 2, maxLength: 60, example: 'café', description: 'Words in the job title' })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @Length(2, 60)
  search?: string;

  @ApiPropertyOptional({ description: '"SSM verified only" (D6)' })
  @IsOptional()
  @Transform(toBool)
  @IsBoolean()
  ssmVerifiedOnly?: boolean;

  @ApiPropertyOptional({ type: 'integer', minimum: 1, maximum: MAX_PAGE, default: DEFAULT_PAGE })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_PAGE)
  limit?: number;
}

export class BrowseJobPositionDto {
  @ApiProperty({ example: 3.0757 })
  @Type(() => Number)
  @IsLatitude()
  latitude!: number;

  @ApiProperty({ example: 101.5864 })
  @Type(() => Number)
  @IsLongitude()
  longitude!: number;
}

/**
 * A job as a student sees it before acceptance. It holds no exact coordinates, no address and
 * no poster ID (browse-jobs minutes D2); a test checks that (`browse.e2e-spec.ts`).
 */
export class BrowseJobSummaryDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({ enum: JobType, enumName: 'JobType' }) type!: JobType;
  @ApiProperty() title!: string;
  @ApiProperty({ enum: JobCategory, enumName: 'JobCategory' }) category!: JobCategory;
  @ApiProperty({ format: 'date-time' }) startsAt!: string;
  @ApiProperty({ format: 'date-time' }) endsAt!: string;
  @ApiPropertyOptional({ type: String, nullable: true, example: 'SS15, Subang Jaya', description: 'The district. Null for jobs posted before it was recorded' })
  area!: string | null;
  @ApiPropertyOptional({ type: String, nullable: true, description: "A business poster's business name; null for an individual poster" })
  businessName!: string | null;
  @ApiProperty({ description: 'The "SSM verified" badge' }) ssmVerified!: boolean;
  @ApiProperty({ example: 2.1, description: 'To the approximate point, rounded to 0.1 km' }) distanceKm!: number;
  @ApiProperty({ description: 'Approximate map point, 200 to 500 m from the place (D2)' }) approxLatitude!: number;
  @ApiProperty() approxLongitude!: number;
  @ApiProperty({ type: 'integer' }) payRateSen!: number;
  @ApiProperty({ type: 'integer' }) paidMinutes!: number;
  @ApiProperty({ type: 'integer', description: 'What one worker receives, in sen' }) totalPerWorkerSen!: number;
  @ApiProperty({ type: 'integer' }) spotsTotal!: number;
  @ApiProperty({ type: 'integer', description: 'Spots not yet taken. Equal to spotsTotal until accepting exists (FR-12)' })
  spotsLeft!: number;
}

export class BrowseJobListDto {
  @ApiProperty({ type: 'integer', description: 'All jobs that match, for "Show 14 jobs"' }) total!: number;
  @ApiProperty({ type: [BrowseJobSummaryDto] }) jobs!: BrowseJobSummaryDto[];
}

export const APPLY_BLOCKS = ['VERIFICATION_REQUIRED'] as const;
export type ApplyBlock = (typeof APPLY_BLOCKS)[number];

/** The job detail (screen 08, FR-09). */
export class BrowseJobDetailDto extends BrowseJobSummaryDto {
  @ApiProperty() description!: string;
  @ApiProperty({ type: [String] }) requirements!: string[];
  @ApiProperty({ description: 'The poster passed the identity check (BR-02)' }) posterVerified!: boolean;
  @ApiProperty({ description: 'False until the student is verified (BR-01, D1)' }) canApply!: boolean;
  @ApiPropertyOptional({ enum: APPLY_BLOCKS, enumName: 'ApplyBlock', nullable: true })
  applyBlockedBy!: ApplyBlock | null;
}
