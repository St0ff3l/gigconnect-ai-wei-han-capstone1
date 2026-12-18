# Minutes: closing the pending decisions (D-01 to D-07)

- Date and time: 16 Nov 2026
- Place / platform: GigConnect decision vote page (claude.ai artifact), then this file
- Chair: Ahmad Ali A Algarni (group leader)
- Minute-taker: Ahmad Ali A Algarni
- Present: Ahmad Ali A Algarni (only vote cast)
- Absent (with or without apology): Abdullah Alata, Ai Wei Han, Mazihang, Justin Valentino (no vote cast)

These are leader decisions, not group votes. The group leader closed each item on 16 Nov 2026. Items D-02 and D-07 were closed when the leader asked for them to be closed in this pull request; their answers are stated below.

## Agenda

1. D-01 to D-07 in `docs/decisions-pending.md`.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | D-01 **Yes**. The poster pays the job value plus 10%; the student receives 100% of the job value. Who pays the gateway's processing fee is still open | BR-05 | Group leader |
| D2 | D-02 **Yes**. Long-term jobs are funded and released one calendar month at a time. Build order: SHORT_TERM jobs first, FR-22 after the core loop works | FR-22, ADR-05 | Group leader (closed in this pull request on the recommended option) |
| D3 | D-03 **No**. There will be a light admin role. Leader's comment: "we need to build a light admin role to manage the platform". Scope in `docs/admin-scope.md` | ADR-09 → ADR-14, FR-24, BR-10, BR-11 | Group leader |
| D4 | D-04 **No as written**. One codebase still serves iOS, Android and web, but it is built in Flutter, not Expo. Leader's comment: "build web and for future we build the app iOS and Android"; later: "we will use Flutter to generate both app, web" | ADR-02 → ADR-13 | Group leader |
| D5 | D-05 **Yes**. Only Abdullah's Chapters 3–4 contain backend architecture, database (ERD) and API design. The leader's comment "Ahmad" was a sign-off (leader, 16 Nov 2026) | Register §12 | Group leader |
| D6 | D-06 **Yes**. The AI engineer (Ai Wei Han) owns the rule-based "Top matches" ranking (FR-08), the reliability score (BR-12), and the eKYC Provider integration, including the confidence threshold that sends unclear cases to the admin queue (ADR-14). All rule-based, under "No advanced AI" (ADR-10) | ADR-10, FR-08, BR-12, FR-03, FR-04 | Group leader |
| D7 | D-07 **Yes**. Only Abdullah's Chapters 3–4 contain test design and traceability. Leader's comment: "go with the suggested" | Register §12 | Group leader |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Review and merge the pull request that records these decisions (register v1.2, ADR-13, ADR-14, admin scope) | Ahmad Ali A Algarni (group leader) | 16 Nov 2026 | Done: merged by the group leader (PR #9) |
| A2 | Update diagrams 01–04 for the Admin actor, and diagram 04 for Flutter; re-export PNGs | Ahmad Ali A Algarni (group leader) | 16 Nov 2026 | Done: diagrams pull request |
| A3 | Explain the D-05 comment "Ahmad" | Ahmad Ali A Algarni | 16 Nov 2026 | Done: a sign-off |
| A4 | Write the AI engineer's Capstone 2 scope (D-06) | Ahmad Ali A Algarni | 16 Nov 2026 | Done: see D6 |
| A5 | Propose who pays the gateway's processing fee (D-01) | TBC | TBC | Open |
| A6 | Confirm or change the **[proposed]** items in `docs/admin-scope.md` | Ahmad Ali A Algarni (group leader) | 16 Nov 2026 | Done: a super admin is seeded first and adds Admins later; second sign-in factor required for admins; release all or refund all, no partial refunds |

## Open questions carried forward

- Who pays the payment gateway's processing fee (D-01)?

## Next meeting

- Date: TBC
- Agenda items: A5; Capstone 2 milestones for Appendix A.
