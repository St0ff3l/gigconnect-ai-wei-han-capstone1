import { Module } from '@nestjs/common';

// M7 Reviews. Owns: reviews (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({})
export class ReviewsModule {}
