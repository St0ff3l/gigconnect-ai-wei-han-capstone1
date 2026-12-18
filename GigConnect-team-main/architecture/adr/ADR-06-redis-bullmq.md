# ADR-06: Redis + BullMQ for cache, rate limits and delayed jobs

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- The Scheduler time actor fires timers: auto-release, no-show detection, reservation expiry and verification expiry (register §2).
- Concrete timers: a 15-min reservation (BR-03), a 48 h auto-release (BR-06), and no-show after 30 min (BR-07).
- A gateway outage must lose no state (NFR-08).

## Decision

Redis with BullMQ for the cache, rate limits and delayed jobs.

## Alternatives

Cron only; RabbitMQ (register §9).

## Consequences

Timers survive restarts, at the cost of one more component to run (register §9).

## Limitation

Redis is one more stateful component to operate and secure. Timers survive a Redis restart only if persistence is configured. BullMQ's production guide asks for "persistence is enabled, preferably AOF" and "maxmemory-policy is noeviction" (BullMQ, n.d., "Going to production", https://docs.bullmq.io/guide/going-to-production, opened 15 Nov 2026).
