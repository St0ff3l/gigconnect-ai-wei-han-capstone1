# ADR-02: One React Native (Expo) codebase for iOS, Android and web

- Status: **Superseded by [ADR-13](ADR-13-flutter-single-client.md)** (leader decision 16 Nov 2026, D-04). Kept for the record; the text below describes the earlier decision.
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Three client surfaces are in scope: iOS, Android and web (register §1, "Clients").
- The API is TypeScript (ADR-03), so a TypeScript client can share types with it (register §9).
- Usability target: SUS ≥ 70 in the prototype test; apply in ≤ 3 taps from job detail (NFR-09).

## Decision

React Native (Expo) for iOS, Android and web, from one codebase.

## Alternatives

Flutter; native (separate iOS and Android apps); a separate web app (register §9).

## Consequences

- One TypeScript codebase shared with the API (register §9).
- The C4 container diagram (04) shows one "Mobile and web app" container. A separate web front end would add a container and change that diagram (architecture/README.md, assumption 4).

## Limitation

The web build gives a less tailored web experience than a dedicated web front end (register §9). If the web developer builds a separate web front end, this ADR and diagram 04 must be revised before the report uses them.
