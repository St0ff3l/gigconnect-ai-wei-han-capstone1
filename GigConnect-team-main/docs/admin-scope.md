# Light admin: scope

Status: agreed, 16 Nov 2026 (the three proposed items were confirmed by the group leader the same day). It follows the leader's decision on D-03 ("we need to build a light admin role to manage the platform"; [minutes](minutes/2026-11-16-pending-decisions.md)) and [ADR-14](../architecture/adr/ADR-14-light-admin-role.md). Requirement: FR-24 in the [decision register](../architecture/00-decision-register.md).

## Principle

Rules act first, the Admin second. Automation and the business rules (BR-01 to BR-14) still decide every case they can. The Admin handles only what they cannot, and every Admin action is recorded.

## Who is an Admin

- A GigConnect team member with the admin role. There is no public sign-up for this role.
- One **super admin** account is created first, by a seed script at setup. The super admin adds further Admins later from the admin screens. No admin account is created from the app's sign-up screens (leader decision, 16 Nov 2026).
- The super admin is an Admin with one extra permission: adding and removing Admin accounts. It has no other powers beyond the Admin's.
- Admin and super admin sign-in needs a second factor, a code from an authenticator app, because an Admin can move frozen money and suspend users (leader decision, 16 Nov 2026).
- The Admin works in the web build of the Flutter app (ADR-13), behind the admin role.

## In scope

| # | Capability | What the Admin can do | Module whose service is called |
| --- | --- | --- | --- |
| A1 | Verification review | See VerificationCases that automation could not decide (for example a low-confidence eKYC result, or an SSM certificate while no SSM API is confirmed, OI-01). Approve or reject each one with a reason. A rejected user can ask for one human review; that request joins this queue | M2 Verification |
| A2 | Disputes | See DISPUTED Bookings that BR-10 does not settle. Release the frozen Payment to the student or refund it to the poster, with a reason. The Payment stays FROZEN until the Admin decides | M6 Payments, M4 Applications |
| A3 | Accounts and jobs | Suspend or reinstate a user account, including one suspended automatically under BR-11. Suspend or reinstate a Job | M1 Identity & Profile, M3 Jobs, M8 Trust & Safety |
| A4 | Reports and audit log | Read the reports filed against a user or Booking, and read the audit log. Read only | M8 Trust & Safety, shared kernel |

## Out of scope

- Analytics dashboards and statistics.
- Content management (editing pages, banners, categories).
- Editing a user's profile or documents.
- Moving money in any other way than releasing or refunding a frozen Payment. No partial refunds or split payments: the Admin releases the full amount or refunds it all (leader decision, 16 Nov 2026).
- Messaging users directly. Users are told about Admin decisions through the normal notifications (FR-21).
- Seeing raw ID images after BR-14 has deleted them.

## Rules for every Admin action

1. The Admin must enter a reason.
2. The action is written to `audit_logs` with the Admin's id, the target, the reason and the time (NFR-12).
3. The action is written to the outbox in the same transaction, so the affected users are notified (ADR-07, FR-21).
4. An Admin cannot act on a case that involves their own account.
5. Documents open only through pre-signed URLs that expire in 5 minutes (NFR-06, ADR-08).
6. Admin endpoints check the admin role on the server for every request (NFR-05), not only in the app.

## Changes this needs elsewhere

| Where | Change | Status |
| --- | --- | --- |
| Decision register | Admin actor (§2), FR-24 (§7), BR-10 and BR-11 (§6), VerificationCase and Payment transitions (§5), ADR-14 (§9) | Done in this pull request |
| Diagram 01, use case | Admin actor on the overview page (UC24–UC27) and a new admin-side page | Done (diagrams pull request, 16 Nov 2026) |
| Diagram 02, DFD | Admin entity on the context diagram, and a new page "DFD Level 1, admin flows" | Done (diagrams pull request, 16 Nov 2026) |
| Diagram 03, system flow | Admin lane on both pages: disputes outside BR-10 (connector A); unclear eKYC results (connectors B, C, D) | Done (diagrams pull request, 16 Nov 2026) |
| Diagram 04, C4 | Admin person on L1 and L2; app container relabelled Flutter (Dart); push through Firebase Cloud Messaging | Done (diagrams pull request, 16 Nov 2026) |
| Figma | Admin screens: queue list, case detail with approve/reject or release/refund, user detail with suspend/reinstate, audit log | Designed in Figma: page "Screens: admin", 96 desktop frames (1440 × 900, one 1024 × 768 and one 1024 × 1402), A01 to A48 with their states (read 18 Nov 2026). A01 to A15 and their states are the agreed scope; A16 to A19 added the missing case types, the photo-deleted state, job dialogs and queue states. A20 to A48 and the new sidebar items go beyond the scope agreed above: verification evidence, job, booking and payment pages, data requests, master data, claiming and notes, appeals, support, the Admin's account, audit export, access and keyboard states, loading and error states for every list, and the confirmation, audit entry, report, job state and own-account screens found by a coverage check. They are proposed in `docs/minutes/2026-11-18-admin-scope-extension.md` and wait for the group's decision. Wording that no source defines is marked "proposed" in the frame |
