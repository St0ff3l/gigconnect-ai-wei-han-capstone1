import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiProperty, ApiTags } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsString, Length } from 'class-validator';
import { AccessTokenGuard, CurrentUser, type AuthUser } from '../../modules/identity/auth/access-token.guard.js';
import { PlacesService } from './places.service.js';

export class PlaceDto {
  @ApiProperty({ example: 'Kopi Corner, Jalan SS 15/4, Subang Jaya, Selangor' }) name!: string;
  @ApiProperty({ example: 3.0757 }) latitude!: number;
  @ApiProperty({ example: 101.5864 }) longitude!: number;
  @ApiProperty({ type: String, nullable: true, example: 'SS15, Subang Jaya', description: 'The district, shown to students before acceptance' })
  area!: string | null;
}

export class PlaceSearchDto {
  @ApiProperty({ minLength: 3, maxLength: 120, example: 'Kopi Corner SS15' })
  @Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @Length(3, 120)
  search!: string;
}

@ApiTags('places')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('places')
export class PlacesController {
  constructor(private readonly places: PlacesService) {}

  /** Address search for the Location field (screen 22). Call it when the user asks, not on every keystroke. */
  @Get()
  @ApiOkResponse({ type: [PlaceDto] })
  searchPlaces(@CurrentUser() user: AuthUser, @Query() dto: PlaceSearchDto): Promise<PlaceDto[]> {
    return this.places.search(user.id, dto.search);
  }
}
