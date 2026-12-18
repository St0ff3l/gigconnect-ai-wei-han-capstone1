import { Module } from '@nestjs/common';

// M8 Trust & Safety. Owns: reports (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({})
export class TrustSafetyModule {}
