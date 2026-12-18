# Minutes: proposal to extend the admin scope

- Date and time: 18 Nov 2026
- Place / platform: written proposal by one decision maker
- Chair: none (a proposal, not a meeting)
- Minute-taker: Abdullah Alata
- Present: Abdullah Alata
- Absent (with or without apology): Ahmad Ali A Algarni (not yet asked), Ai Wei Han, Mazihang, Justin Valentino (not consulted)

Abdullah and Ahmad both decide what the project builds. Abdullah has decided that the missing admin features below go into the project. This is a change to the agreed admin scope (`docs/admin-scope.md`, agreed 16 Nov 2026), so it needs Ahmad's agreement before the scope file or the register change. Until then nothing below is recorded as agreed.

The reason: a review of the admin screens against a live deployment found that the light admin (ADR-14) cannot decide a verification case without the selfie and the match result, cannot see a job, a booking or a payment, and has nowhere to handle data requests or the values the app depends on.

## Agenda

1. Which extra admin features go into the project.
2. How they are marked until they are built.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | Proposed: add these to the admin scope. (a) Verification evidence: the selfie, the automatic match result and the tries used on a case, and a poster identity case (Figma A20, A21). (b) An admin job page and a read-only booking page with its report (A22, A23), and a Reports entry in the sidebar. (c) Payments, read only, with a failed payment page (A24, A25). (d) Data requests, where a person asks to see, correct or delete their data (A26, A27). (e) Master data: the universities with their international-office emails, and the limits and fee the app already uses (A28, A29). (f) Sidebar: Jobs, Reports, Payments, Data requests, Master data, My account and a queue count. (g) Working screens for the Admin: claiming a case and internal notes (A30, A31), appeals against a suspension (A32), the Admin's own account (A33), exporting the audit log (A34), support requests (A35, A36), a Reports list (A37), changing an office email (A38) and closing a data request (A39) with a reason. (h) Safety and access: a session-expiry warning (A40), the document viewer with the 5-minute countdown (A41), a no-access page (A42), a narrow window with an icon sidebar (A43), and keyboard and focus states (A44). (i) Loading and error states for every list and a case page. (j) Found by a coverage check against the scope, the rules and the register states: confirmation steps before money moves (A08c, A08d), what the app recorded on a dispute (A08, A08b), the last super admin cannot be removed (A13e), one audit entry (A12e), one report from a poster and from a student (A37d, A37e), a suspended and a completed job page (A22b, A22c), and the rule that an Admin cannot act on their own account, shown for a case and a user page (A06i, A10c). (k) Dialog states and the narrow layout: changing a master data value (A45), a dialog while it saves (A46) and when saving fails (A47), and a case page at 1024 px with the evidence and decision stacked (A48) | FR-24, ADR-14, BR-14, NFR-06, `docs/admin-scope.md` | Proposed by Abdullah. Waiting for Ahmad |
| D2 | Proposed: every item in D1 is "designed only" until it is built. The build order is set by both decision makers. What is not built goes into the report as future work, with the reason | FR-24 | Proposed by Abdullah. Waiting for Ahmad |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Confirm, change or refuse D1 and D2 | Ahmad Ali A Algarni | TBC | Open |
| A2 | Set the build order together | Abdullah Alata, Ahmad Ali A Algarni | TBC | Waiting for A1 |
| A3 | Check the finished frames: look through all of them, measure contrast, text and button sizes, and test with a keyboard and a screen reader on the web build. The narrow layout is drawn for the queue (A43) and a case page (A48); other pages follow the same pattern | Abdullah Alata | TBC | Open |
| A4 | After A1, update `docs/admin-scope.md` and FR-24 in the register | Abdullah Alata (register owner) | TBC | Waiting for A1 |

## Open questions carried forward

- What must be kept, and for how long, when a person asks to delete their data? [VERIFY-MY] (PDPA; BR-14 already deletes raw ID images after 30 days).
- Who handles a failed payment? The register has the state `FAILED` and no admin action; the Payments screens show it read only.
- Where do "Need help?" requests go? No support channel is defined.
- What may an Admin confirm for a compliance case when the international office has not answered?
- The sidebar change also renames the queue page to "Queue", to match the sidebar.

## Next meeting

- Date: TBC
- Agenda items: A1 and A2.
