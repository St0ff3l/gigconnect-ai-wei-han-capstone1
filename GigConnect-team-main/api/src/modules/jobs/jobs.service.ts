import { HttpStatus, Injectable } from '@nestjs/common';
import type { Job } from '../../generated/prisma/client.js';
import { AccountType, JobStatus, JobType } from '../../generated/prisma/enums.js';
import { apiError } from '../../platform/http/api-error.js';
import { isInMalaysia } from '../../platform/maps/maps-provider.js';
import { PrismaService } from '../../platform/prisma/prisma.service.js';
import { IdentityDirectoryService } from '../identity/directory/identity-directory.service.js';
import { VerificationStatusService } from '../verification/verification-status.service.js';
import type { JobDto, JobInputDto } from './dto/job.dto.js';
import { approximatePoint } from './job-location.js';
import { jobMoney } from './job-money.js';
import { PAID_MINUTES_MAX, PAID_MINUTES_MIN, PAID_MINUTES_STEP, START_MAX_AHEAD_MS, START_MIN_LEAD_MS } from './jobs.constants.js';

const POSTERS: AccountType[] = [AccountType.INDIVIDUAL_POSTER, AccountType.BUSINESS_POSTER];

/** FR-07: a poster's own jobs, from draft to open. */
@Injectable()
export class JobsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly directory: IdentityDirectoryService,
    private readonly verification: VerificationStatusService,
  ) {}

  async listMine(posterId: string): Promise<JobDto[]> {
    await this.assertPoster(posterId);
    const jobs = await this.prisma.job.findMany({ where: { posterId }, orderBy: { createdAt: 'desc' } });
    return jobs.map((job) => this.toDto(job));
  }

  async getMine(posterId: string, id: string): Promise<JobDto> {
    return this.toDto(await this.load(posterId, id));
  }

  /** Saves the form as a DRAFT. Publishing is a separate step, so an unverified poster keeps the work. */
  async create(posterId: string, dto: JobInputDto): Promise<JobDto> {
    await this.assertPoster(posterId);
    this.assertShape(dto);
    return this.toDto(await this.prisma.job.create({ data: { posterId, ...this.fields(dto), ...this.approx(dto) } }));
  }

  /** A poster can edit a job until the first application arrives (leader decision D13). */
  async update(posterId: string, id: string, dto: JobInputDto): Promise<JobDto> {
    const job = await this.load(posterId, id);
    if (!this.canEdit(job)) {
      throw apiError(HttpStatus.CONFLICT, 'JOB_NOT_EDITABLE', 'This job can no longer be edited.');
    }
    this.assertShape(dto);
    // An open job is visible to students, so its start must still be bookable.
    if (job.status === JobStatus.OPEN) this.assertStartWindow(dto.startsAt);
    // A new place gets a new approximate point; the same place keeps the one it has (D2).
    const moved = job.latitude !== dto.latitude || job.longitude !== dto.longitude;
    return this.toDto(
      await this.prisma.job.update({ where: { id }, data: { ...this.fields(dto), ...(moved && this.approx(dto)) } }),
    );
  }

  /** DRAFT → OPEN (register §5). BR-02: only a verified poster can publish. */
  async publish(posterId: string, id: string): Promise<JobDto> {
    const job = await this.load(posterId, id);
    if (job.status !== JobStatus.DRAFT) {
      throw apiError(HttpStatus.CONFLICT, 'JOB_NOT_A_DRAFT', 'This job is already posted.');
    }
    if (!(await this.verification.badges(posterId)).verified) {
      throw apiError(
        HttpStatus.FORBIDDEN,
        'VERIFICATION_REQUIRED',
        'Verify your identity before you post a job. Your job is saved as a draft.',
      );
    }
    this.assertStartWindow(job.startsAt);
    const { count } = await this.prisma.job.updateMany({
      where: { id, status: JobStatus.DRAFT },
      data: { status: JobStatus.OPEN, publishedAt: new Date() },
    });
    if (count === 0) throw apiError(HttpStatus.CONFLICT, 'JOB_NOT_A_DRAFT', 'This job is already posted.');
    return this.getMine(posterId, id);
  }

  /** DRAFT or OPEN → CANCELLED. Refunds for accepted workers (BR-08) come with bookings (FR-13). */
  async cancel(posterId: string, id: string): Promise<JobDto> {
    await this.load(posterId, id);
    const { count } = await this.prisma.job.updateMany({
      where: { id, status: { in: [JobStatus.DRAFT, JobStatus.OPEN] } },
      data: { status: JobStatus.CANCELLED, cancelledAt: new Date() },
    });
    if (count === 0) throw apiError(HttpStatus.CONFLICT, 'JOB_NOT_CANCELLABLE', 'This job can no longer be cancelled.');
    return this.getMine(posterId, id);
  }

  /** Removes a draft that was never posted. */
  async deleteDraft(posterId: string, id: string): Promise<void> {
    await this.load(posterId, id);
    const { count } = await this.prisma.job.deleteMany({ where: { id, status: JobStatus.DRAFT } });
    if (count === 0) throw apiError(HttpStatus.CONFLICT, 'JOB_NOT_A_DRAFT', 'Only a draft can be deleted. Cancel the job instead.');
  }

  /** OPEN jobs whose start has passed with nobody booked become EXPIRED (register §5). */
  async expireStarted(now = new Date()): Promise<number> {
    // No bookings exist yet (FR-12), so every open job that has started has zero bookings.
    const { count } = await this.prisma.job.updateMany({
      where: { status: JobStatus.OPEN, startsAt: { lte: now } },
      data: { status: JobStatus.EXPIRED },
    });
    return count;
  }

  private async assertPoster(userId: string): Promise<void> {
    const account = await this.directory.getAccount(userId);
    if (!POSTERS.includes(account.accountType)) {
      throw apiError(HttpStatus.FORBIDDEN, 'POSTERS_ONLY', 'Only job posters can post jobs.');
    }
  }

  /** A job the caller owns. Somebody else's job answers 404, like one that does not exist. */
  private async load(posterId: string, id: string): Promise<Job> {
    const job = await this.prisma.job.findFirst({ where: { id, posterId } });
    if (!job) throw apiError(HttpStatus.NOT_FOUND, 'JOB_NOT_FOUND', 'We could not find that job.');
    return job;
  }

  /** The rules that hold for every saved job, draft or open (leader decisions D11 and D13). */
  private assertShape(dto: JobInputDto): void {
    if (dto.type !== JobType.SHORT_TERM) {
      throw apiError(HttpStatus.BAD_REQUEST, 'LONG_TERM_NOT_AVAILABLE', 'Long-term jobs are coming soon. Post a short-term job for now.');
    }
    const shiftMinutes = (dto.endsAt.getTime() - dto.startsAt.getTime()) / 60_000;
    if (shiftMinutes < PAID_MINUTES_MIN || shiftMinutes > PAID_MINUTES_MAX) {
      throw apiError(HttpStatus.BAD_REQUEST, 'JOB_TIMES_INVALID', 'The end time must be 1 to 12 hours after the start time.');
    }
    if (dto.paidMinutes % PAID_MINUTES_STEP !== 0 || dto.paidMinutes > shiftMinutes) {
      throw apiError(HttpStatus.BAD_REQUEST, 'JOB_HOURS_INVALID', 'Paid hours go in half-hour steps and cannot be longer than the shift.');
    }
    if (!isInMalaysia(dto.latitude, dto.longitude)) {
      throw apiError(HttpStatus.BAD_REQUEST, 'LOCATION_OUTSIDE_MALAYSIA', 'Choose a location in Malaysia.');
    }
  }

  private fields(dto: JobInputDto) {
    const { type, title, category, description, startsAt, endsAt, locationName, latitude, longitude } = dto;
    const area = dto.area || null;
    const { spotsTotal, payRateSen, paidMinutes, requirements } = dto;
    return {
      type,
      title,
      category,
      description,
      startsAt,
      endsAt,
      locationName,
      area,
      latitude,
      longitude,
      spotsTotal,
      payRateSen,
      paidMinutes,
      requirements,
    };
  }

  /** The fixed approximate point students see (browse-jobs minutes D2). */
  private approx(place: { latitude: number; longitude: number }) {
    const p = approximatePoint(place);
    return { approxLatitude: p.latitude, approxLongitude: p.longitude };
  }

  private assertStartWindow(startsAt: Date): void {
    const lead = startsAt.getTime() - Date.now();
    if (lead < START_MIN_LEAD_MS) {
      throw apiError(HttpStatus.BAD_REQUEST, 'JOB_STARTS_TOO_SOON', 'The job must start at least 2 hours from now. Change the date or time.');
    }
    if (lead > START_MAX_AHEAD_MS) {
      throw apiError(HttpStatus.BAD_REQUEST, 'JOB_STARTS_TOO_LATE', 'The job must start within the next 90 days.');
    }
  }

  private canEdit(job: Job): boolean {
    // M4 will answer "has applications" once applications exist (FR-10); until then none do.
    return job.status === JobStatus.DRAFT || job.status === JobStatus.OPEN;
  }

  private toDto(job: Job): JobDto {
    return {
      id: job.id,
      status: job.status,
      type: job.type,
      title: job.title,
      category: job.category,
      description: job.description,
      startsAt: job.startsAt.toISOString(),
      endsAt: job.endsAt.toISOString(),
      locationName: job.locationName,
      area: job.area,
      latitude: job.latitude,
      longitude: job.longitude,
      spotsTotal: job.spotsTotal,
      payRateSen: job.payRateSen,
      paidMinutes: job.paidMinutes,
      requirements: job.requirements,
      ...jobMoney(job.payRateSen, job.paidMinutes),
      canEdit: this.canEdit(job),
      canCancel: job.status === JobStatus.DRAFT || job.status === JobStatus.OPEN,
      publishedAt: job.publishedAt?.toISOString() ?? null,
      createdAt: job.createdAt.toISOString(),
    };
  }
}
