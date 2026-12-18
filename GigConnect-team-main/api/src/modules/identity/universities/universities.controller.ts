import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiProperty, ApiTags } from '@nestjs/swagger';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';

export class UniversityDto {
  @ApiProperty({ format: 'uuid' }) id!: string;
  @ApiProperty({ example: "Taylor's University" }) name!: string;
}

@ApiTags('identity')
@Controller('universities')
export class UniversitiesController {
  constructor(private readonly prisma: PrismaService) {}

  /** The student sign-up drop-down (screen 03). */
  @Get()
  @ApiOkResponse({ type: [UniversityDto] })
  list(): Promise<UniversityDto[]> {
    return this.prisma.university.findMany({ select: { id: true, name: true }, orderBy: { name: 'asc' } });
  }
}
