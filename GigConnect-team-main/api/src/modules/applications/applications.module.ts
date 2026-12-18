import { Module } from '@nestjs/common';

// M4 Applications. Owns: applications, bookings, work_periods (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({})
export class ApplicationsModule {}
