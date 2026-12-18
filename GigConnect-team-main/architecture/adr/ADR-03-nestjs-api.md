# ADR-03: NestJS (TypeScript) API

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- The modular monolith (ADR-01) needs a framework-level module system that maps onto modules M1–M9 (register §3).
- Adapters for external systems must be swappable (NFR-10), which needs dependency injection.
- The client was TypeScript under ADR-02. Under ADR-13 it is Flutter (Dart) and takes its types from the OpenAPI contract (ADR-11).
- The background worker runs from the same codebase (diagram 04, C4 L2: "Background worker [Container: NestJS + BullMQ, same codebase]").

## Decision

NestJS (TypeScript) for the API and the worker.

## Alternatives

Express; Spring Boot; Django (register §9).

## Consequences

The module system maps onto bounded contexts, dependency injection enables adapters, and the API and worker share one language (register §9). Since ADR-13 the client is Dart, so the team works in two languages.

## Limitation

The API and the worker are tied to one framework and one language (TypeScript), so replacing NestJS later would touch every module. Derived from the decision.
