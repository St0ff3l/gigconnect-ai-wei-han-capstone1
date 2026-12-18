import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  Equals,
  IsBoolean,
  IsEmail,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';
import { AccountType, UserRole } from '../../../../generated/prisma/enums.js';

export const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);
const lower = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim().toLowerCase() : value);

/** Accepts "+60 12-345 6789" or "012 345 6789"; stores E.164 (+60123456789). */
export const phone = ({ value }: { value: unknown }) => {
  if (typeof value !== 'string') return value;
  const digits = value.replace(/[\s-]/g, '');
  return digits.startsWith('0') ? `+60${digits.slice(1)}` : digits;
};

export const PASSWORD_MIN = 8;

/**
 * Names and business names go into emails to third parties (the international office, FR-05)
 * and onto screens other people read, so they may not hold line breaks or other control
 * characters, the invisible marks that reverse the direction of text (U+202A to U+202E and
 * U+2066 to U+2069, which can make a name display as something else), angle brackets, or a
 * web address.
 */
export const SAFE_NAME = /^(?!.*(?:https?:|www\.|:\/\/))[^\p{Cc}\u202A-\u202E\u2066-\u2069<>]*$/iu;
export const safeName = (field: string) => ({
  message: `${field} cannot contain line breaks, hidden direction marks, < or >, or a web address`,
});

class SignUpBase {
  @ApiProperty({ example: 'Aisyah Rahman' })
  @Transform(trim)
  @IsString()
  @Length(2, 100)
  @Matches(SAFE_NAME, safeName('fullName'))
  fullName!: string;

  @ApiProperty({ example: 'aisyah.rahman@sd.taylors.edu.my' })
  @Transform(lower)
  @IsEmail()
  @MaxLength(254)
  email!: string;

  @ApiProperty({ example: '+60 12 345 6789', description: 'Stored as E.164' })
  @Transform(phone)
  @Matches(/^\+[1-9]\d{7,14}$/, { message: 'phone must be a valid phone number' })
  phone!: string;

  @ApiProperty({ minLength: PASSWORD_MIN, example: 'correct-horse-battery' })
  @IsString()
  @MinLength(PASSWORD_MIN)
  @MaxLength(128)
  password!: string;

  @ApiProperty({ description: 'Must be true: "I agree to the terms and privacy policy" (FR-01)' })
  @Equals(true, { message: 'you must agree to the terms and privacy policy' })
  acceptedTerms!: boolean;
}

export class StudentSignUpDto extends SignUpBase {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  universityId!: string;

  @ApiProperty({ description: '"I\'m an international student." (decides the compliance step, FR-05)' })
  @IsBoolean()
  isInternational!: boolean;
}

export class PosterSignUpDto extends SignUpBase {
  @ApiPropertyOptional({ example: 'Kopi Corner', description: 'Present = business poster' })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @Length(1, 120)
  @Matches(SAFE_NAME, safeName('businessName'))
  businessName?: string;
}

export class LogInDto {
  @ApiProperty({ example: 'aisyah.rahman@sd.taylors.edu.my' })
  @Transform(lower)
  @IsEmail()
  email!: string;

  @ApiProperty()
  @IsString()
  @MaxLength(128)
  password!: string;
}

export class RefreshDto {
  @ApiPropertyOptional({ description: 'Mobile only. The web app sends the httpOnly cookie instead.' })
  @IsOptional()
  @IsString()
  refreshToken?: string;
}

export class VerifyCodeDto {
  @ApiProperty({ example: '482913' })
  @Matches(/^\d{6}$/, { message: 'code must be 6 digits' })
  code!: string;
}

export class ForgotPasswordDto {
  @ApiProperty()
  @Transform(lower)
  @IsEmail()
  email!: string;
}

export class ResetPasswordDto {
  @ApiProperty()
  @Transform(lower)
  @IsEmail()
  email!: string;

  @ApiProperty({ example: '482913' })
  @Matches(/^\d{6}$/, { message: 'code must be 6 digits' })
  code!: string;

  @ApiProperty({ minLength: PASSWORD_MIN })
  @IsString()
  @MinLength(PASSWORD_MIN)
  @MaxLength(128)
  newPassword!: string;
}

export class UserDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty() email!: string;
  @ApiProperty() fullName!: string;
  @ApiProperty({ enum: AccountType, enumName: 'AccountType' }) accountType!: AccountType;
  @ApiProperty({ enum: UserRole, enumName: 'UserRole' }) role!: UserRole;
  @ApiProperty({ description: 'True for a student who has not confirmed the university email yet (FR-02)' })
  needsEmailVerification!: boolean;
}

export class AuthSessionDto {
  @ApiProperty() accessToken!: string;
  @ApiProperty({ example: 900, description: 'Seconds' }) accessTokenExpiresIn!: number;
  @ApiPropertyOptional({ description: 'Mobile only. On web it is set as an httpOnly cookie.' })
  refreshToken?: string;
  @ApiProperty({ type: UserDto }) user!: UserDto;
}
