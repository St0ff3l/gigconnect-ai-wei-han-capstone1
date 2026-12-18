# ADR-16: Owners of the proposed admin work data

- Status: Proposed (waiting for both decision makers; minutes 2026-11-18-admin-scope-extension). It does not supersede or edit [ADR-14](ADR-14-light-admin-role.md).
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.
- Scope: the new data in the proposed admin scope extension ([minutes](../../docs/minutes/2026-11-18-admin-scope-extension.md), D1) that no module in register §3 owns: case claims and internal notes, suspension appeals, support requests, data requests and master data (diagram 02, "DFD Level 1, admin flows": D11 to D15). If both decision makers agree, it would amend the scope of ADR-14 (the data the light admin works on), not its decision.

## Context

- ADR-14: the admin is a role, not a module. Admin actions call the owning module's application service, and every action is written to `audit_logs` (register §3; ADR-14).
- A module reads or writes only its own tables. Cross-module calls go through the other module's application service interface or through outbox events (register §3). A lint rule enforces this boundary (NFR-11). The shared kernel holds only `outbox_events` and `audit_logs` (register §3).
- D1 proposes screens that keep new data: claiming a case and internal notes (Figma A30, A31), appeals against a suspension (A32), support requests (A35, A36), data requests (A26, A27, A39), and master data: the universities with their international-office emails, and the limits and fee the app already uses (A28, A29, A38, A45) (minutes 2026-11-18, D1 (d), (e), (g), (k)). Nothing in D1 is agreed: action A1 waits for Ahmad (minutes 2026-11-18).
- The other proposed items keep no new data. Verification evidence, the job and booking pages, payments read only, the Admin's own account and the audit log export read data that M1, M2, M3, M4, M6 and the shared kernel already own (minutes 2026-11-18, D1 (a) to (c), (g); derived).
- Diagrams 01 and 02 already draw these items in amber. On the use case overview, UC36, UC37, UC40 and UC43 are in the M1 package; UC32, UC34 and UC41 are in M8; UC33, UC35 and UC42 are in a package "No owning module yet". On "DFD Level 1, admin flows", D12 Suspension appeals belongs to 8.0; D14 Data requests and D15 Limits and fee belong to 1.0, and 3.0 and 6.0 read D15; D11 Case claims and notes and D13 Support requests belong to the proposed processes 10.0 and 11.0, which have no owning module.
- Open points that bear on ownership (minutes 2026-11-18, open questions; `docs/admin-scope.md`, out of scope). No support channel is defined, and a reply to a user would be "Messaging users directly", which is out of scope. Correcting data on request conflicts with "Editing a user's profile or documents". What must be kept after a deletion request is undefined [VERIFY-MY]. The fee (BR-05) and the job limits (minutes 2026-11-16-verification-profile-and-jobs, D13) were set by decisions, and content management is out of scope (register §1).
- Load: NFR-02 targets 10 times the year-1 target (1,000 users, 500 jobs a month) on two API instances (register §8). The number of Admins and of admin cases is not recorded anywhere (TBC).

## Decision

Proposed: option 1. Each item goes to the module that owns its subject. Only case claims and internal notes go to the shared kernel.

| Proposed data (diagram 02) | Owner | Why (source) |
| --- | --- | --- |
| D12 Suspension appeals (UC34, UC41) | M8 Trust & Safety | M8 applies BR-11 and publishes AccountSuspended; an appeal is about that suspension (register §3, §6) |
| D14 Data requests (UC36, UC43) | M1 Identity & Profile | FR-23 (account deletion and personal data export) and `consent_records` belong to M1 (register §3, §7) |
| D15: universities and their international-office emails | M1 Identity & Profile | `universities` is an M1 table (register §3); the office email serves FR-05 (minutes 2026-11-16-verification-profile-and-jobs, D5) |
| D15: job limits | M3 Jobs | They apply when a Poster posts a job (FR-07; minutes 2026-11-16-verification-profile-and-jobs, D13) |
| D15: verification limits, if A29 lists them | M2 Verification | They apply to verification cases (same minutes, D6). Which limits A29 shows is not recorded in the repository (TBC) |
| D15: platform fee | M6 Payments | BR-05 charges it on the WorkPeriod payment (register §6) |
| D13 Support requests (UC35, UC42) | M8 Trust & Safety, provisionally | No module owns "help" as a subject. The nearest is a user's report of a problem (FR-19, M8). The owner is reopened when a support channel is decided |
| D11 Case claims and internal notes (UC33) | Shared kernel | A claim or a note attaches to a case of any type: a verification case (M2), a dispute (M6, M4), an appeal (M8), a data request (M1) or a support request. Like `audit_logs`, it names its target by type and id and does not read the target's tables (derived from register §3) |

What stays the same:

- Every write goes through the owning module's application service, and rules 1 to 6 of `docs/admin-scope.md` apply to every Admin action (ADR-14).
- An admin queue that lists cases of several types asks each owning module for its open cases. It does not read their tables (register §3; derived).
- No module and no container is added. The data lives in the Database container (diagram 04, C4 L2).
- A claim is advisory. It shows the other Admins who is working on a case and does not stop them deciding it. Two Admins still cannot both decide one case: the owning module accepts a decision only while the case is open, checked in the same transaction under a row lock, the pattern BR-04 already uses (register §6; proposed in minutes 2026-11-20-admin-design-choices, D3). This is why claims can sit in the shared kernel: no module has to read them before it decides.

What would change the recommendation:

- Both decision makers want replies or threads on support requests. That is messaging, and chat is out of scope (register §1), so it needs a scope decision first. After that, option 3, or an external help desk behind a port (NFR-10), which would add an external system (TBC).
- Both decision makers want a claim to stop other Admins from deciding a case, checked in the same transaction as each module's decision. Then claims would sit better in each owning module (the variant under Alternatives). This proposal is that a claim does not block (see "What stays the same").
- Both decision makers want the extension built as one part that can be removed whole (minutes 2026-11-18, D2), and agree to change ADR-14. Then option 2.
- Master data stays fixed in code and an Admin may not change it. Then D15 is not needed.

## Alternatives

| | Option 1: owner by subject; claims and notes in the shared kernel (proposed) | Option 2: a new Admin module owns all admin work data | Option 3: a new Support module for support requests; the rest as option 1 |
| --- | --- | --- | --- |
| Fit with ADR-14 | Keeps "a role, not a module" | Contradicts it. ADR-14 would have to be superseded, which this proposal does not do | Keeps it for the Admin; adds a module for one user-facing feature |
| Fit with register §3 | Each table has one owner that applies it | The module would hold data whose subject other modules own: an appeal changes M8's suspension, a data request reads and deletes M1's personal data, the limits and fee drive M3 and M6. It would either read their tables, which §3 forbids, or call their services for every step | As option 1; support requests get their own owner |
| Change to the pack | The shared kernel grows; M1, M3, M6 and M8 grow (M2 too if A29 lists verification limits); no new module number | A new module in register §3; FR-24's module list, the diagram 01 packages and the diagram 02 processes change | A new module in register §3; process 11.0 on diagram 02 gets an owner |
| If items are not built (minutes 2026-11-18, D2) | Tables are left out of several modules | One module is left out | One module is left out, and tables from several others |
| Scope risk | Low: admin data stays next to the rules it serves | Moves toward the "full admin dashboard" that ADR-14 rejected and the back-office features that register §1 puts out of scope | A module for a feature that has no channel and an open conflict with "Messaging users directly" |
| Admin queue across case types | One call per owning module | One table | As option 1 |

Variant of option 1, not proposed: claims and notes kept in each owning module (on verification cases, reports, appeals, data requests and support requests). The shared kernel stays at two tables, but the claim logic repeats in up to five modules (derived).

## Consequences

- ADR-14 is not edited. If both decision makers agree, its scope grows through action A4 of the minutes (`docs/admin-scope.md` and FR-24), and register §3 changes in the same pull request: the shared kernel gains claims and notes, and M1, M3, M6 and M8 gain the items above. Table names belong to the database design, which is individual material (register §12).
- Diagram 02 would change after agreement. D15 is drawn under 1.0, with copies read by 3.0 and 6.0; under this decision the job limits belong to 3.0 (M3) and the fee to 6.0 (M6), so D15 would be split. 11.0 would merge into 8.0, and 10.0 would be owned by the shared kernel. Diagram 01 would move UC35 and UC42 from "No owning module yet" to M8 (derived).
- Today the job limits are constants in the API code (OI-14 in `docs/open-items.md`). Owning them as data in M3 changes how a decided value is changed: by an Admin, with a reason and an audit entry, instead of by a code change (derived).
- The shared kernel would hold data that changes (a claim is taken and released), not only append-only records and events (derived).
- An admin queue built from one call per module makes more requests than one table would. It is expected to stay inside NFR-01, but with the number of Admins unknown (TBC) this is not measured (derived).

## Limitation

This decision says where the data would live, not whether the features are built. It lapses for any item that the decision makers refuse (minutes 2026-11-18, D1, D2). Support requests have only a provisional owner, because the channel and the conflict with "Messaging users directly" are open. Putting data requests in M1 does not settle what must be kept after a deletion request [VERIFY-MY], or whether a correction is allowed. Putting the fee and the limits in M6 and M3 does not settle whether an Admin may change values that decisions set (BR-05; minutes 2026-11-16-verification-profile-and-jobs, D13). Keeping a shared kernel small is established consensus in domain-driven design, verify source; claims and notes are a step away from that (derived).
