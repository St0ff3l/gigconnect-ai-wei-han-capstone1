# Minutes: design choices for the admin diagrams

- Date and time: 20 Nov 2026
- Place / platform: written choices by one decision maker
- Chair: none (written choices, not a meeting)
- Minute-taker: Abdullah Alata
- Present: Abdullah Alata
- Absent (with or without apology): Ahmad Ali A Algarni (not yet asked), Ai Wei Han, Mazihang, Justin Valentino (not consulted)

Three questions were left open when diagram 04 and ADR-16 were updated (pull request #42). Abdullah answered them as the owner of the architecture pack. D1 only records scope that is already agreed. D2 and D3 are details of features in the proposed admin scope extension (`docs/minutes/2026-11-18-admin-scope-extension.md`, D1 (g)), so they stay proposed until Ahmad answers that proposal (its action A1).

## Agenda

1. How the super admin is drawn on C4.
2. How the audit log export works.
3. Whether claiming a case stops other Admins from deciding it.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | The super admin is drawn as a line in the Admin box on C4, not as a separate person: it uses the same web build and differs from an Admin by one permission (`docs/admin-scope.md`). The use case diagram keeps the generalisation. Register §2 now names the super admin in the Admin row | Register §2, diagrams 01 and 04 | Abdullah (architecture owner); records agreed scope |
| D2 | Proposed: the audit log export (Figma A34, UC32) is streamed directly by the API application for the period the Admin chooses. No copy is kept in object storage, and the export itself is written to `audit_logs`. If one export grows too large for a single request, the background worker would build it and hand it over through a 5-minute pre-signed URL (TBC) | Extension minutes D1 (g), NFR-01, NFR-06, NFR-12, diagram 04 | Proposed by Abdullah. Waiting for Ahmad |
| D3 | Proposed: a case claim (Figma A30) is advisory. It shows the other Admins who is working on a case and does not stop them deciding it. A double decision is prevented by the owning module, which accepts a decision only while the case is open, checked under a row lock in the same transaction (the pattern of BR-04) | Extension minutes D1 (g), ADR-16 | Proposed by Abdullah. Waiting for Ahmad |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Check that Figma A34 shows a period picker and a direct download, and that A30 and A31 show "Claimed by" without disabling the decision buttons for other Admins | Abdullah Alata | TBC | Open |
| A2 | Confirm, change or refuse D2 and D3 together with the extension (extension minutes, A1) | Ahmad Ali A Algarni | TBC | Waiting for extension A1 |

## Open questions carried forward

- None beyond those in the extension minutes.

## Next meeting

- Date: TBC
- Agenda items: extension minutes A1 and A2.
