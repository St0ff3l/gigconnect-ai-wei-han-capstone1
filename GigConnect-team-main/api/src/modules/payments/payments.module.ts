import { Module } from '@nestjs/common';

// M6 Payments. Owns: payments, ledger_accounts, ledger_transactions, ledger_entries, payouts, webhook_events (register §3).
// Other modules call this one through its exported services or outbox events, never its tables.
@Module({})
export class PaymentsModule {}
