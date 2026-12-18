# ADR-01: Modular monolith with ports and adapters

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- The system splits into nine modules (M1–M9) plus a shared kernel, and a module reads or writes only its own tables (register §3).
- Money movements must be atomic and never duplicated: double-entry ledger (NFR-03) and zero overbooking under concurrent accepts (NFR-04, BR-04). Accepting a worker touches Applications (M4) and Payments (M6) in one step (FR-12).
- Five external systems (payment, eKYC, SSM, maps, push/email) must be swappable without touching business rules (register §2, NFR-10).
- Five-person student team (register §9, ADR-01 consequence).

## Decision

One deployable and one PostgreSQL database, split into modules that own their tables. Each module is layered internally. External systems sit behind ports with adapters.

## Alternatives

Microservices; Backend-as-a-Service (Supabase/Firebase); plain layered monolith (register §9).

## Consequences

- One deployable and one database for a five-person team; modules can be extracted later; boundaries need discipline (register §9).
- The module boundary rule is enforced by a lint rule (NFR-11).
- Cross-module calls go through application service interfaces or outbox events (register §3, ADR-07).

## Limitation

Process isolation does not enforce module boundaries. Only review discipline and the NFR-11 lint rule do. Because there is one database and one deployable, an outage of that database stops every module, and no module can be scaled on its own (derived from the decision).
