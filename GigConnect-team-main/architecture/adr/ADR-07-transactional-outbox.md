# ADR-07: Transactional outbox for domain events

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Modules publish domain events, and Notifications (M9) only consumes them (register §3).
- A status-change notification must arrive within 10 s at p95 (NFR-07).
- A gateway outage must lose no state (NFR-08).
- Every process writes domain events to the outbox in the same transaction as its own data change (diagram 02, DFD Level 1 note; diagram 03, gig lifecycle note).

## Decision

A transactional outbox: events are written to `outbox_events` (shared kernel, register §3) in the same transaction as the state change and relayed afterwards.

## Alternatives

Direct calls to push/email inside transactions (register §9).

## Consequences

Delivery is at-least-once, so consumers must be idempotent (register §9).

## Limitation

Duplicate deliveries are expected by design, so every consumer needs its own idempotency check. End-to-end notification latency includes the relay interval, which has to stay well inside NFR-07's 10 s budget. Derived from the decision.
