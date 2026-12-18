import { Controller, Get, ServiceUnavailableException } from '@nestjs/common';
import { ApiOkResponse, ApiServiceUnavailableResponse, ApiTags } from '@nestjs/swagger';
import { PrismaService } from '../prisma/prisma.service.js';

export interface HealthStatus {
  status: 'ok';
  database: 'up';
  postgis: string;
}

@ApiTags('platform')
@Controller('health')
export class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  @ApiOkResponse({ description: 'The API, PostgreSQL and PostGIS are reachable.' })
  @ApiServiceUnavailableResponse({ description: 'The database or PostGIS is not reachable.' })
  async check(): Promise<HealthStatus> {
    try {
      const [row] = await this.prisma.$queryRaw<{ version: string }[]>`SELECT postgis_lib_version() AS version`;
      return { status: 'ok', database: 'up', postgis: row.version };
    } catch {
      throw new ServiceUnavailableException({ status: 'error', database: 'down' });
    }
  }
}
