import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayUnique,
  IsArray,
  IsDate,
  IsIn,
  IsInt,
  IsLatitude,
  IsLongitude,
  IsOptional,
  IsString,
  Length,
  Max,
  Min,
} from 'class-validator';
import { JobCategory, JobStatus, JobType } from '../../../generated/prisma/enums.js';
import {
  PAID_MINUTES_MAX,
  PAID_MINUTES_MIN,
  PAY_RATE_MAX_SEN,
  PAY_RATE_MIN_SEN,
  REQUIREMENTS_MAX,
  REQUIREMENT_MAX_LENGTH,
  SPOTS_MAX,
  SPOTS_MIN,
} from '../jobs.constants.js';

const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);
const trimEach = ({ value }: { value: unknown }) =>
  Array.isArray(value) ? value.map((v: unknown) => (typeof v === 'string' ? v.trim() : v)) : value;

/** The three steps of "Post a job" (screens 21 to 23), sent together. */
export class JobInputDto {
  @ApiProperty({ enum: JobType, enumName: 'JobType', description: 'Only SHORT_TERM can be posted until FR-22' })
  @IsIn(Object.values(JobType))
  type!: JobType;

  @ApiProperty({ example: 'Weekend café crew', minLength: 3, maxLength: 80 })
  @Transform(trim)
  @IsString()
  @Length(3, 80)
  title!: string;

  @ApiProperty({ enum: JobCategory, enumName: 'JobCategory' })
  @IsIn(Object.values(JobCategory))
  category!: JobCategory;

  @ApiProperty({ example: 'Weekend breakfast rush, training included.', minLength: 10, maxLength: 1000 })
  @Transform(trim)
  @IsString()
  @Length(10, 1000)
  description!: string;

  @ApiProperty({ format: 'date-time', description: 'UTC. At least 2 hours from now and at most 90 days ahead' })
  @Type(() => Date)
  @IsDate()
  startsAt!: Date;

  @ApiProperty({ format: 'date-time', description: 'UTC. After the start, at most 12 hours later' })
  @Type(() => Date)
  @IsDate()
  endsAt!: Date;

  @ApiProperty({ example: 'Kopi Corner, SS15 Subang', maxLength: 200 })
  @Transform(trim)
  @IsString()
  @Length(3, 200)
  locationName!: string;

  @ApiPropertyOptional({ example: 'SS15, Subang Jaya', maxLength: 80, description: 'The district from the address search; students see this before acceptance' })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @Length(1, 80)
  area?: string;

  @ApiProperty({ example: 3.0757 })
  @IsLatitude()
  latitude!: number;

  @ApiProperty({ example: 101.5864 })
  @IsLongitude()
  longitude!: number;

  @ApiProperty({ type: 'integer', minimum: SPOTS_MIN, maximum: SPOTS_MAX })
  @IsInt()
  @Min(SPOTS_MIN)
  @Max(SPOTS_MAX)
  spotsTotal!: number;

  @ApiProperty({ type: 'integer', minimum: PAY_RATE_MIN_SEN, maximum: PAY_RATE_MAX_SEN, description: 'Pay per hour in sen (RM16.00 = 1600)' })
  @IsInt()
  @Min(PAY_RATE_MIN_SEN)
  @Max(PAY_RATE_MAX_SEN)
  payRateSen!: number;

  @ApiProperty({ type: 'integer', minimum: PAID_MINUTES_MIN, maximum: PAID_MINUTES_MAX, description: 'Paid time per worker in minutes, in half-hour steps' })
  @IsInt()
  @Min(PAID_MINUTES_MIN)
  @Max(PAID_MINUTES_MAX)
  paidMinutes!: number;

  @ApiProperty({ type: [String], maxItems: REQUIREMENTS_MAX, example: ['BM + English', 'Closed-toe shoes'] })
  @Transform(trimEach)
  @IsArray()
  @ArrayMaxSize(REQUIREMENTS_MAX)
  @ArrayUnique()
  @IsString({ each: true })
  @Length(1, REQUIREMENT_MAX_LENGTH, { each: true })
  requirements!: string[];
}

export class JobDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({ enum: JobStatus, enumName: 'JobStatus' }) status!: JobStatus;
  @ApiProperty({ enum: JobType, enumName: 'JobType' }) type!: JobType;
  @ApiProperty() title!: string;
  @ApiProperty({ enum: JobCategory, enumName: 'JobCategory' }) category!: JobCategory;
  @ApiProperty() description!: string;
  @ApiProperty({ format: 'date-time' }) startsAt!: string;
  @ApiProperty({ format: 'date-time' }) endsAt!: string;
  @ApiProperty() locationName!: string;
  @ApiPropertyOptional({ type: String, nullable: true }) area!: string | null;
  @ApiProperty() latitude!: number;
  @ApiProperty() longitude!: number;
  @ApiProperty({ type: 'integer' }) spotsTotal!: number;
  @ApiProperty({ type: 'integer' }) payRateSen!: number;
  @ApiProperty({ type: 'integer' }) paidMinutes!: number;
  @ApiProperty({ type: [String] }) requirements!: string[];
  @ApiProperty({ type: 'integer', description: 'What one worker receives, in sen' }) totalPerWorkerSen!: number;
  @ApiProperty({ type: 'integer', description: 'BR-05: 10% of the pay, in sen' }) platformFeeSen!: number;
  @ApiProperty({ type: 'integer', description: 'What the poster pays when accepting one worker, in sen' })
  posterPaysPerWorkerSen!: number;
  @ApiProperty({ description: 'True for a draft, and for an open job with no applications yet' }) canEdit!: boolean;
  @ApiProperty({ description: 'True for a draft or an open job' }) canCancel!: boolean;
  @ApiPropertyOptional({ type: String, format: 'date-time', nullable: true }) publishedAt!: string | null;
  @ApiProperty({ format: 'date-time' }) createdAt!: string;
}
