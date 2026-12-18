import { Module } from '@nestjs/common';
import { IdentityModule } from '../identity/identity.module.js';
import { VerificationModule } from '../verification/verification.module.js';
import { BrowseJobsController } from './browse/browse.controller.js';
import { BrowseJobsService } from './browse/browse.service.js';
import { JobsMaintenanceService } from './jobs-maintenance.service.js';
import { JobsController } from './jobs.controller.js';
import { JobsService } from './jobs.service.js';

// M3 Jobs. Owns: jobs (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({
  imports: [IdentityModule, VerificationModule],
  // BrowseJobsController first, so GET /jobs/browse is matched before any /jobs/:id route.
  controllers: [BrowseJobsController, JobsController],
  providers: [JobsService, BrowseJobsService, JobsMaintenanceService],
})
export class JobsModule {}
