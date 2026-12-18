import { Module } from '@nestjs/common';

// M9 Notifications. Owns: notifications (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({})
export class NotificationsModule {}
