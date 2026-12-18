import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { IdentityModule } from './modules/identity/identity.module.js';
import { VerificationModule } from './modules/verification/verification.module.js';
import { JobsModule } from './modules/jobs/jobs.module.js';
import { ApplicationsModule } from './modules/applications/applications.module.js';
import { AttendanceModule } from './modules/attendance/attendance.module.js';
import { PaymentsModule } from './modules/payments/payments.module.js';
import { ReviewsModule } from './modules/reviews/reviews.module.js';
import { TrustSafetyModule } from './modules/trust-safety/trust-safety.module.js';
import { NotificationsModule } from './modules/notifications/notifications.module.js';
import { AuditModule } from './platform/audit/audit.module.js';
import { HealthController } from './platform/health/health.controller.js';
import { MailModule } from './platform/mail/mail.module.js';
import { MapsModule } from './platform/maps/maps.module.js';
import { PrismaModule } from './platform/prisma/prisma.module.js';
import { RedisModule } from './platform/redis/redis.module.js';
import { PrivateStorageModule } from './platform/storage/storage.module.js';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    RedisModule,
    MailModule,
    AuditModule,
    PrivateStorageModule,
    MapsModule,
    IdentityModule,
    VerificationModule,
    JobsModule,
    ApplicationsModule,
    AttendanceModule,
    PaymentsModule,
    ReviewsModule,
    TrustSafetyModule,
    NotificationsModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
