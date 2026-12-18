import { Module } from '@nestjs/common';

// M5 Attendance. Owns: check_ins, submissions (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({})
export class AttendanceModule {}
