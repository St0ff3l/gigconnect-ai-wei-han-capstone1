# Appendix A: Milestones, Features and Responsibility Map (draft)

Status: draft structure, 15 Nov 2026. It is built from the functional requirement IDs in `architecture/00-decision-register.md` §7 (v1.2).

**Provisional layout.** The proposal template that defines this appendix has not yet been checked against this file. Align the columns and milestone names with the template before this goes into the proposal.

**Rule for this file.** An owner cell holds a name only when the group has agreed it, and the agreement is recorded in `docs/minutes/` or a signed log sheet. Every other cell stays "TBC". Nobody fills in another member's cell.

## A.1 Milestones

| ID | Milestone | Deliverable | Target date | Owner | Status | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| MS-01 | Architecture pack, shared subset | Decision register v1.1; diagrams 01–04 (use case, DFD, system flow, C4 L1/L2) | 15 Nov 2026 (register date) | Abdullah Alata | Drafted; awaiting group confirmation (`docs/decisions-pending.md`) | `architecture/` |
| MS-02 | TBC (from proposal template) | TBC | TBC | TBC | TBC | |
| MS-03 | TBC (from proposal template) | TBC | TBC | TBC | TBC | |

Add milestones from the template and the module schedule. Do not add dates that the module guide or the supervisor has not set.

## A.2 Features and responsibility

Columns: FR ID, requirement and module (from the register, verbatim), priority (from the register), lead, support. "Lead" is the member accountable for the feature in Capstone 2; "support" is anyone else working on it.

| FR | Requirement | Module | Priority | Lead | Support |
| --- | --- | --- | --- | --- | --- |
| FR-01 | Register with account type (local student, international student, individual poster, business poster) and record PDPA consent | M1 | Core | TBC | TBC |
| FR-02 | Sign in with email and password; students confirm their university email by OTP | M1 | Core | TBC | TBC |
| FR-03 | Student verification: upload student ID card and selfie; automated eKYC check | M2 | Core | TBC | TBC |
| FR-04 | Poster verification: ID and selfie; business adds SSM number and certificate checked against the SSM Registry | M2 | Core | TBC | TBC |
| FR-05 | International student compliance: request confirmation from the University International Office; show only process, verification status and approval status | M2 | Core | TBC | TBC |
| FR-06 | Manage profile (skills, photo; business details) | M1 | Core | TBC | TBC |
| FR-07 | Post a job in three steps (basics, when and where, pay and review), short-term or long-term, 1–10 spots | M3 | Core | TBC | TBC |
| FR-08 | Browse jobs on a map and a list with filters (job type, category, pay, date, distance) and rule-based "Top matches" | M3 | Core | TBC | TBC |
| FR-09 | View job detail with poster verification badge and safety banner | M3 | Core | TBC | TBC |
| FR-10 | Apply for a job with availability confirmation and an optional note | M4 | Core | TBC | TBC |
| FR-11 | View applicants and applicant profiles (rating, completed gigs, on-time %, verification) | M4 | Core | TBC | TBC |
| FR-12 | Accept or decline an applicant; accepting holds payment through the Payment Gateway | M4, M6 | Core | TBC | TBC |
| FR-13 | Withdraw an application or cancel a booking under BR-08 | M4 | Core | TBC | TBC |
| FR-14 | Check in by scanning the poster's QR code at the job location (BR-13) | M5 | Core | TBC | TBC |
| FR-15 | Submit completion with checklist and proof photo | M5 | Core | TBC | TBC |
| FR-16 | Approve completion and release payment; auto-release under BR-06 | M5, M6 | Core | TBC | TBC |
| FR-17 | Wallet: available and held balances, earnings history, payout to bank | M6 | Core | TBC | TBC |
| FR-18 | Rate and review the other party after completion | M7 | Core | TBC | TBC |
| FR-19 | Report a problem with role-specific categories and evidence (BR-09, BR-10) | M8 | Core | TBC | TBC |
| FR-20 | Enforce automated trust rules (BR-07, BR-11, BR-12) | M8 | Core | TBC | TBC |
| FR-21 | Notify users by push, email and in-app inbox on status changes | M9 | Core | TBC | TBC |
| FR-22 | Long-term bookings: one WorkPeriod per month, each funded and released separately | M4, M6 | Optional | TBC | TBC |
| FR-23 | Account deletion and personal data export | M1 | Value added | TBC | TBC |
| FR-24 | Admin: review verification cases that automation cannot decide, resolve disputes outside BR-10 (release or refund), suspend and reinstate accounts and jobs, view reports and the audit log (ADR-14) | M1, M2, M6, M8 | Core | TBC | TBC |

FR-22 is "Optional" in the register. D-02 was closed Yes on 16 Nov 2026: it is built after the SHORT_TERM core loop.

## A.3 Cross-cutting responsibilities

These artefacts are not features. They have owners, and the owners must match the role map in the root README once that map is confirmed against the Project documents.

| Area | Artefact | Owner | Source |
| --- | --- | --- | --- |
| System architecture | Decision register, diagrams 01–04, ADRs | Abdullah Alata | Register header ("Owner: Abdullah Alata (system architecture)") |
| UI/UX | Branding (Direction A "Soft Signal"; Direction G "Mint Ink" was retired on 4 Dec 2026), Figma prototype, HCI evaluation | Abdullah Alata | `architecture/README.md` ("your UI/UX role, in Figma"); Abdullah's brief, 15 Nov 2026; brand direction confirmed by Abdullah, 16 Nov 2026 |
| Project management | Schedule, log sheets, minutes | TBC | |
| Testing | Test plan, UAT, SUS test (NFR-09) | TBC | |
| Business analysis | Fee model (BR-05), stakeholder analysis | TBC | |
| AI (rule-based) | Rule-based "Top matches" ranking (FR-08), reliability score (BR-12), eKYC Provider integration and its confidence threshold (FR-03, FR-04). No ML (ADR-10) | Ai Wei Han | D-06, `docs/minutes/2026-11-16-pending-decisions.md` |
