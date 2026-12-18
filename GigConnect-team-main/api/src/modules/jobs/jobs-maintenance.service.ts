import { Inject, Injectable, Logger, OnApplicationBootstrap, OnModuleDestroy } from '@nestjs/common';
import { Redis } from 'ioredis';
import { REDIS } from '../../platform/redis/redis.module.js';
import { JobsService } from './jobs.service.js';

const RUN_EVERY_MS = 5 * 60 * 1000;
const LOCK_KEY = 'jobs:maintenance:lock';

/**
 * The timed work of M3 (register §2, Scheduler): an open job whose start has passed expires.
 * It reads what is due from the database. Like M2's, it runs on a timer here and moves onto
 * BullMQ with the other timers when that is built (ADR-06).
 */
@Injectable()
export class JobsMaintenanceService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(JobsMaintenanceService.name);
  private timer?: NodeJS.Timeout;

  constructor(
    private readonly jobs: JobsService,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  onApplicationBootstrap(): void {
    // Tests call JobsService.expireStarted() themselves.
    if (process.env.NODE_ENV === 'test') return;
    this.timer = setInterval(() => void this.run().catch((e) => this.logger.error(`Maintenance failed: ${String(e)}`)), RUN_EVERY_MS);
    this.timer.unref();
  }

  onModuleDestroy(): void {
    clearInterval(this.timer);
  }

  /** With two API instances (NFR-02), only the one that takes the lock runs. */
  private async run(): Promise<void> {
    if (!(await this.redis.set(LOCK_KEY, '1', 'PX', RUN_EVERY_MS / 2, 'NX'))) return;
    const expired = await this.jobs.expireStarted();
    if (expired > 0) this.logger.log(`Expired ${expired} open job(s) whose start has passed`);
  }
}
