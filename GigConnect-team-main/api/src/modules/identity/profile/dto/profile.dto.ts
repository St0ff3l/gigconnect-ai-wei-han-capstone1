import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  ArrayUnique,
  IsArray,
  IsIn,
  IsInt,
  IsLatitude,
  IsLongitude,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
  Max,
  MaxLength,
  Min,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import { AccountType } from '../../../../generated/prisma/enums.js';
import { phone, SAFE_NAME, safeName, trim } from '../../auth/dto/auth.dto.js';
import {
  ASSISTANT_MAX_MESSAGES,
  ASSISTANT_MESSAGE_MAX,
  MAX_SKILLS,
  PHOTO_CONTENT_TYPES,
  PHOTO_MAX_BYTES,
  POSTER_ABOUT_MAX,
} from '../profile.constants.js';

export class SkillDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({ example: 'Barista' }) name!: string;
}

export class ProfileDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty() fullName!: string;
  @ApiProperty({ description: 'True once the name was matched against an ID; it can no longer be edited' })
  fullNameLocked!: boolean;
  @ApiProperty() email!: string;
  @ApiProperty({ example: '+60123456789' }) phone!: string;
  @ApiProperty({ enum: AccountType, enumName: 'AccountType' }) accountType!: AccountType;
  @ApiPropertyOptional({ type: String, nullable: true, description: 'Pre-signed link to the photo, valid 5 minutes' })
  photoUrl!: string | null;
  @ApiPropertyOptional({ type: String, nullable: true, description: 'Students only' })
  universityName!: string | null;
  @ApiProperty({ type: [SkillDto], description: 'Students only; empty for posters' }) skills!: SkillDto[];
  @ApiPropertyOptional({ type: String, nullable: true }) about!: string | null;
  @ApiPropertyOptional({ type: String, nullable: true, description: 'Posters only' })
  businessName!: string | null;
  @ApiPropertyOptional({ type: String, nullable: true, description: 'Posters only: the usual work address ("Use my address")' })
  addressName!: string | null;
  @ApiPropertyOptional({ type: String, nullable: true, description: 'Posters only: the district of that address' })
  addressArea!: string | null;
  @ApiPropertyOptional({ type: Number, nullable: true }) latitude!: number | null;
  @ApiPropertyOptional({ type: Number, nullable: true }) longitude!: number | null;
  @ApiProperty({ description: 'True when the AI profile chat can be used (students, and the service is configured)' })
  assistantAvailable!: boolean;
}

/** Posters only: the usual work address, as chosen from the address search. An empty name clears it. */
export class AddressDto {
  @ApiProperty({ example: 'Kopi Corner, Jalan SS 15/4, Subang Jaya, Selangor', maxLength: 200 })
  @Transform(trim)
  @IsString()
  @MaxLength(200)
  name!: string;

  @ApiProperty({ example: 3.0757 })
  @IsLatitude()
  latitude!: number;

  @ApiProperty({ example: 101.5864 })
  @IsLongitude()
  longitude!: number;

  @ApiPropertyOptional({ example: 'SS15, Subang Jaya', maxLength: 80, description: 'The district, from the address search' })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @MaxLength(80)
  area?: string;
}

/** Send only the fields to change. `null` or an empty string clears `about` and `businessName`. */
export class UpdateProfileDto {
  @ApiPropertyOptional({ example: 'Aisyah Rahman' })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @Length(2, 100)
  @Matches(SAFE_NAME, safeName('fullName'))
  fullName?: string;

  @ApiPropertyOptional({ example: '+60 12 345 6789', description: 'Stored as E.164' })
  @IsOptional()
  @Transform(phone)
  @Matches(/^\+[1-9]\d{7,14}$/, { message: 'phone must be a valid phone number' })
  phone?: string;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    description: 'Up to 300 characters for students, 500 for posters. Null or an empty string clears it',
  })
  @ValidateIf((_, value) => value !== null && value !== undefined)
  @Transform(trim)
  @IsString()
  @MaxLength(POSTER_ABOUT_MAX)
  about?: string | null;

  @ApiPropertyOptional({ type: [String], format: 'uuid', description: 'Students only: replaces the skills (up to 10)' })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(MAX_SKILLS)
  @ArrayUnique()
  @IsUUID(undefined, { each: true })
  skillIds?: string[];

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    description:
      'Posters only. A name makes the account a business poster; null or an empty string makes it an individual poster',
  })
  @ValidateIf((_, value) => value !== null && value !== undefined)
  @Transform(trim)
  @IsString()
  @MaxLength(120)
  @Matches(SAFE_NAME, safeName('businessName'))
  businessName?: string | null;

  @ApiPropertyOptional({ type: () => AddressDto, description: 'Posters only. An empty name clears the address' })
  @IsOptional()
  @ValidateNested()
  @Type(() => AddressDto)
  address?: AddressDto;
}

export class CreatePhotoUploadDto {
  @ApiProperty({ enum: PHOTO_CONTENT_TYPES, enumName: 'PhotoContentType' })
  @IsIn(PHOTO_CONTENT_TYPES)
  contentType!: string;

  @ApiProperty({ type: 'integer', minimum: 1, maximum: PHOTO_MAX_BYTES, description: 'Exact size in bytes (up to 5 MB)' })
  @IsInt()
  @Min(1)
  @Max(PHOTO_MAX_BYTES)
  sizeBytes!: number;
}

export class PhotoUploadDto {
  @ApiProperty({ format: 'uuid' }) photoId!: string;
  @ApiProperty({ description: 'PUT the photo here, with exactly `headers`. Expires in 5 minutes.' }) uploadUrl!: string;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } }) headers!: Record<string, string>;
  @ApiProperty({ format: 'date-time' }) expiresAt!: string;
}

export class SetPhotoDto {
  @ApiProperty({ format: 'uuid', description: 'From the upload step, after the PUT succeeded' })
  @IsUUID()
  photoId!: string;
}

export const AssistantRole = { user: 'user', assistant: 'assistant' } as const;
export type AssistantRole = (typeof AssistantRole)[keyof typeof AssistantRole];

export class AssistantMessageDto {
  @ApiProperty({ enum: AssistantRole, enumName: 'AssistantRole' })
  @IsIn(Object.values(AssistantRole))
  role!: AssistantRole;

  @ApiProperty({ maxLength: ASSISTANT_MESSAGE_MAX })
  @Transform(trim)
  @IsString()
  @Length(1, ASSISTANT_MESSAGE_MAX)
  content!: string;
}

export class ProfileAssistantRequestDto {
  @ApiProperty({
    type: [AssistantMessageDto],
    description: 'The whole conversation so far, oldest first, ending with the student\'s new message',
  })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(ASSISTANT_MAX_MESSAGES)
  @ValidateNested({ each: true })
  @Type(() => AssistantMessageDto)
  messages!: AssistantMessageDto[];
}

export class ProfileProposalDto {
  @ApiProperty({ type: [SkillDto], description: 'From the fixed list only' }) skills!: SkillDto[];
  @ApiProperty({ description: 'A draft "About me", up to 300 characters' }) about!: string;
}

export class ProfileAssistantReplyDto {
  @ApiProperty() reply!: string;
  @ApiPropertyOptional({
    type: ProfileProposalDto,
    nullable: true,
    description: 'Set when the assistant has enough to suggest a profile. Nothing is saved until the student accepts it.',
  })
  proposal!: ProfileProposalDto | null;
}
