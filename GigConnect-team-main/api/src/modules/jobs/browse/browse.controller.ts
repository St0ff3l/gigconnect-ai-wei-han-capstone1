import { Controller, Get, Param, ParseUUIDPipe, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { AccessTokenGuard, CurrentUser, type AuthUser } from '../../identity/auth/access-token.guard.js';
import { BrowseJobDetailDto, BrowseJobListDto, BrowseJobPositionDto, BrowseJobsQueryDto } from './browse.dto.js';
import { BrowseJobsService } from './browse.service.js';

/** Students only; a signed-out visitor sees no jobs (browse-jobs minutes D1). */
@ApiTags('browse')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('jobs/browse')
export class BrowseJobsController {
  constructor(private readonly browse: BrowseJobsService) {}

  /** The student's job list and its filters (FR-08; screens 06 and 32). */
  @Get()
  @ApiOkResponse({ type: BrowseJobListDto })
  browseJobs(@CurrentUser() user: AuthUser, @Query() query: BrowseJobsQueryDto): Promise<BrowseJobListDto> {
    return this.browse.list(user.id, query);
  }

  /** One job as a student sees it before acceptance (FR-09; screen 08). */
  @Get(':id')
  @ApiOkResponse({ type: BrowseJobDetailDto })
  browseJob(
    @CurrentUser() user: AuthUser,
    @Param('id', ParseUUIDPipe) id: string,
    @Query() from: BrowseJobPositionDto,
  ): Promise<BrowseJobDetailDto> {
    return this.browse.detail(user.id, id, from);
  }
}
