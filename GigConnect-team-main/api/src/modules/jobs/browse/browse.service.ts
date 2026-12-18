import { HttpStatus, Injectable } from '@nestjs/common';
import { Prisma } from '../../../generated/prisma/client.js';
import { AccountType, JobStatus, type JobCategory, type JobType } from '../../../generated/prisma/enums.js';
import { apiError } from '../../../platform/http/api-error.js';
import { PrismaService } from '../../../platform/prisma/prisma.service.js';
import { IdentityDirectoryService } from '../../identity/directory/identity-directory.service.js';
import { VerificationStatusService } from '../../verification/verification-status.service.js';
import { roundedKm, type Point } from '../job-location.js';
import { jobMoney } from '../job-money.js';
import { DEFAULT_PAGE, DEFAULT_RADIUS_KM } from './browse.constants.js';
import type { BrowseJobDetailDto, BrowseJobListDto, BrowseJobsQueryDto, BrowseJobSummaryDto } from './browse.dto.js';
import { CANDIDATE_LIMIT, rankJobs } from './job-ranking.js';

const STUDENTS: AccountType[] = [AccountType.LOCAL_STUDENT, AccountType.INTERNATIONAL_STUDENT];

/** One row of the raw search. Exact coordinates and the address are never selected (D2). */
interface Row {
  id: string;
  poster_id: string;
  type: JobType;
  title: string;
  category: JobCategory;
  description: string;
  requirements: string[];
  starts_at: Date;
  ends_at: Date;
  area: string | null;
  approx_latitude: number;
  approx_longitude: number;
  spots_total: number;
  pay_rate_sen: number;
  paid_minutes: number;
  distance_m: number;
}

/**
 * FR-08 and FR-09: OPEN jobs near a student, before their start (browse-jobs minutes D8).
 * Radius search in raw SQL on the GiST-indexed approximate point (ADR-04, ADR-15).
 */
@Injectable()
export class BrowseJobsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly directory: IdentityDirectoryService,
    private readonly verification: VerificationStatusService,
  ) {}

  async list(studentId: string, q: BrowseJobsQueryDto): Promise<BrowseJobListDto> {
    await this.assertStudent(studentId);
    const where = await this.where(q);
    const origin = this.origin(q);
    const [candidates, [{ count }]] = await Promise.all([
      this.prisma.$queryRaw<Row[]>`
        SELECT ${COLUMNS}, ST_Distance(j.approx_location, ${origin}) AS distance_m
        FROM jobs.jobs j
        WHERE ${where}
        ORDER BY j.approx_location <-> ${origin}, j.starts_at, j.id
        LIMIT ${CANDIDATE_LIMIT}`,
      this.prisma.$queryRaw<{ count: bigint }[]>`SELECT count(*) AS count FROM jobs.jobs j WHERE ${where}`,
    ]);
    const ranked = rankJobs(candidates.map((r) => ({ ...r, distanceMetres: r.distance_m, startsAt: r.starts_at })));
    const page = ranked.slice(0, q.limit ?? DEFAULT_PAGE);
    const names = await this.directory.businessNames(unique(page.map((r) => r.poster_id)));
    const ssm = await this.verification.ssmVerifiedAmong(unique(page.map((r) => r.poster_id)));
    return {
      total: Number(count),
      jobs: page.map((r) => this.summary(r, names.get(r.poster_id) ?? null, ssm.has(r.poster_id))),
    };
  }

  /** A job a student may see: OPEN and not started (D8). Anything else answers 404. */
  async detail(studentId: string, jobId: string, from: Point): Promise<BrowseJobDetailDto> {
    await this.assertStudent(studentId);
    const origin = this.origin(from);
    const [row] = await this.prisma.$queryRaw<Row[]>`
      SELECT ${COLUMNS}, ST_Distance(j.approx_location, ${origin}) AS distance_m
      FROM jobs.jobs j
      WHERE j.id = ${jobId}::uuid AND j.status = ${JobStatus.OPEN}::jobs."JobStatus" AND j.starts_at > now()`;
    if (!row) throw apiError(HttpStatus.NOT_FOUND, 'JOB_NOT_FOUND', 'This job is no longer open.');
    const [names, poster, student] = await Promise.all([
      this.directory.businessNames([row.poster_id]),
      this.verification.badges(row.poster_id),
      this.verification.badges(studentId),
    ]);
    return Object.assign(this.summary(row, names.get(row.poster_id) ?? null, poster.ssmVerified), {
      description: row.description,
      requirements: row.requirements,
      posterVerified: poster.verified,
      canApply: student.verified,
      applyBlockedBy: student.verified ? null : ('VERIFICATION_REQUIRED' as const),
    });
  }

  private async where(q: BrowseJobsQueryDto): Promise<Prisma.Sql> {
    const radiusMetres = (q.radiusKm ?? DEFAULT_RADIUS_KM) * 1000;
    const parts: Prisma.Sql[] = [
      Prisma.sql`j.status = ${JobStatus.OPEN}::jobs."JobStatus"`,
      Prisma.sql`j.starts_at > now()`,
      Prisma.sql`ST_DWithin(j.approx_location, ${this.origin(q)}, ${radiusMetres})`,
    ];
    if (q.category) parts.push(Prisma.sql`j.category = ${q.category}::jobs."JobCategory"`);
    if (q.minPayRateSen) parts.push(Prisma.sql`j.pay_rate_sen >= ${q.minPayRateSen}`);
    if (q.startsFrom) parts.push(Prisma.sql`j.starts_at >= ${q.startsFrom}`);
    if (q.startsBefore) parts.push(Prisma.sql`j.starts_at < ${q.startsBefore}`);
    if (q.search) parts.push(Prisma.sql`j.title ILIKE ${'%' + escapeLike(q.search) + '%'}`);
    if (q.ssmVerifiedOnly) {
      // M2 answers who has the badge (register §3); the jobs table is filtered by that list.
      const ids = await this.verification.ssmVerifiedUserIds();
      parts.push(ids.length ? Prisma.sql`j.poster_id = ANY(${ids}::uuid[])` : Prisma.sql`false`);
    }
    return Prisma.join(parts, ' AND ');
  }

  private origin(p: Point): Prisma.Sql {
    return Prisma.sql`ST_SetSRID(ST_MakePoint(${p.longitude}, ${p.latitude}), 4326)::geography`;
  }

  private summary(r: Row, businessName: string | null, ssmVerified: boolean): BrowseJobSummaryDto {
    return {
      id: r.id,
      type: r.type,
      title: r.title,
      category: r.category,
      startsAt: r.starts_at.toISOString(),
      endsAt: r.ends_at.toISOString(),
      area: r.area,
      businessName,
      ssmVerified,
      distanceKm: roundedKm(r.distance_m),
      approxLatitude: r.approx_latitude,
      approxLongitude: r.approx_longitude,
      payRateSen: r.pay_rate_sen,
      paidMinutes: r.paid_minutes,
      totalPerWorkerSen: jobMoney(r.pay_rate_sen, r.paid_minutes).totalPerWorkerSen,
      spotsTotal: r.spots_total,
      // Bookings arrive with FR-12; until then no spot is taken.
      spotsLeft: r.spots_total,
    };
  }

  private async assertStudent(userId: string): Promise<void> {
    const account = await this.directory.getAccount(userId);
    if (!STUDENTS.includes(account.accountType)) {
      throw apiError(HttpStatus.FORBIDDEN, 'STUDENTS_ONLY', 'Only students can browse jobs.');
    }
  }
}

/** The columns a student may receive. latitude, longitude and location_name are not among them (D2). */
const COLUMNS = Prisma.raw(
  [
    'j.id',
    'j.poster_id',
    'j.type',
    'j.title',
    'j.category',
    'j.description',
    'j.requirements',
    'j.starts_at',
    'j.ends_at',
    'j.area',
    'j.approx_latitude',
    'j.approx_longitude',
    'j.spots_total',
    'j.pay_rate_sen',
    'j.paid_minutes',
  ].join(', '),
);

const unique = (ids: string[]) => [...new Set(ids)];
const escapeLike = (s: string) => s.replace(/[\\%_]/g, (c) => `\\${c}`);
