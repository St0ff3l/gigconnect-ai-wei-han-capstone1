# ADR-14: Light admin role

- Status: Accepted (leader decision, 16 Nov 2026, D-03; decision register v1.2). Supersedes [ADR-09](ADR-09-no-admin-role.md).
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.
- Scope: [docs/admin-scope.md](../../docs/admin-scope.md).

## Context

- D-03 asked whether to keep no admin role. The group leader answered no on 16 Nov 2026: "we need to build a light admin role to manage the platform" ([minutes](../../docs/minutes/2026-11-16-pending-decisions.md)).
- ADR-09's stated limitation: false rejections and unresolved disputes get no human review inside the system.
- BR-10 sent every dispute it could not decide to a support email outside the system.
- No API for the SSM Registry is confirmed (OI-01 in `docs/open-items.md`), so an automated SSM check may not be possible.

## Decision

A light admin role. Automation and rules still act first. An Admin handles only what they cannot:

1. verification cases that automation cannot decide;
2. disputes outside BR-10, by releasing or refunding the frozen Payment;
3. suspending and reinstating accounts and jobs;
4. reading reports and the audit log.

The admin is a role, not a module. Admin actions call the owning module's application service, and every action is written to `audit_logs` (NFR-12). The admin screens are part of the Flutter web build (ADR-13).

## Alternatives

No admin role (ADR-09, superseded); a full admin dashboard with analytics and content management.

## Consequences

- "Who resolves a dispute?" has an answer inside the system (derived).
- A rejected student or poster can ask for a human review (derived).
- If no SSM API exists, an Admin can check SSM certificates by hand, which keeps FR-04 possible (derived from OI-01).
- New requirement FR-24 and a new actor "Admin" in register §2. BR-10 and BR-11 now refer to the Admin.
- Diagrams 01 (use case), 02 (DFD), 03 (system flow) and 04 (C4) now show the Admin: a new admin-side use case page, a new "DFD Level 1, admin flows" page, an Admin lane on both system-flow pages, and the Admin person on C4 L1 and L2.

## Limitation

The Admin is a person, so disputes and reviews wait for that person's time, and a decision can be wrong. Admin accounts are high-value targets: they can move frozen money and suspend users. Every action needs a reason and an audit entry, and an Admin must not act on a case that involves their own account (derived).
