# ADR-04: PostgreSQL 16 + PostGIS

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Every money movement is a balanced double-entry ledger transaction (NFR-03). Money is stored as integer sen and timestamps as UTC `timestamptz` (register §4).
- A job never has more active bookings than spots, enforced in one transaction with a row lock (BR-04, NFR-04).
- Students browse jobs on a map with a distance filter (FR-08). Radius search over 10,000 jobs must finish within 500 ms at p95 (NFR-01).

## Decision

PostgreSQL 16 with the PostGIS extension.

## Alternatives

MongoDB; MySQL (register §9).

## Consequences

ACID transactions for money, a GiST index for radius search, and JSONB where the schema needs flexibility (register §9).

## Limitation

A relational schema needs managed migrations. Combined with ADR-01, one database instance serves every module, so its availability caps the availability of the whole system (NFR-08 target: 99.5% monthly). Derived from ADR-01 and this decision.
