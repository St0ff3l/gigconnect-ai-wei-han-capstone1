import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Post, Put, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiCreatedResponse, ApiNoContentResponse, ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { AccessTokenGuard, CurrentUser, type AuthUser } from '../identity/auth/access-token.guard.js';
import { JobDto, JobInputDto } from './dto/job.dto.js';
import { JobsService } from './jobs.service.js';

@ApiTags('jobs')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('jobs')
export class JobsController {
  constructor(private readonly jobs: JobsService) {}

  /** "Your jobs" on the poster's home (screen 20), newest first. */
  @Get('mine')
  @ApiOkResponse({ type: [JobDto] })
  listMyJobs(@CurrentUser() user: AuthUser): Promise<JobDto[]> {
    return this.jobs.listMine(user.id);
  }

  @Get('mine/:id')
  @ApiOkResponse({ type: JobDto })
  getMyJob(@CurrentUser() user: AuthUser, @Param('id', ParseUUIDPipe) id: string): Promise<JobDto> {
    return this.jobs.getMine(user.id, id);
  }

  /** Saves "Post a job" (screens 21 to 23) as a draft. */
  @Post()
  @ApiCreatedResponse({ type: JobDto })
  createJob(@CurrentUser() user: AuthUser, @Body() dto: JobInputDto): Promise<JobDto> {
    return this.jobs.create(user.id, dto);
  }

  /** Replaces a draft, or an open job that has no applications yet. */
  @Put(':id')
  @ApiOkResponse({ type: JobDto })
  updateJob(
    @CurrentUser() user: AuthUser,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: JobInputDto,
  ): Promise<JobDto> {
    return this.jobs.update(user.id, id, dto);
  }

  /** "Post job": the draft becomes OPEN. Needs a verified poster (BR-02). */
  @Post(':id/publish')
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: JobDto })
  publishJob(@CurrentUser() user: AuthUser, @Param('id', ParseUUIDPipe) id: string): Promise<JobDto> {
    return this.jobs.publish(user.id, id);
  }

  @Post(':id/cancel')
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: JobDto })
  cancelJob(@CurrentUser() user: AuthUser, @Param('id', ParseUUIDPipe) id: string): Promise<JobDto> {
    return this.jobs.cancel(user.id, id);
  }

  /** Deletes a draft that was never posted. */
  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  deleteDraftJob(@CurrentUser() user: AuthUser, @Param('id', ParseUUIDPipe) id: string): Promise<void> {
    return this.jobs.deleteDraft(user.id, id);
  }
}
