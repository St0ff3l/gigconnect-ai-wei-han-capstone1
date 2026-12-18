# Minutes: the admin app, who builds the admin, and the pull request queue

- Date and time: 10 Dec 2026
- Place / platform: decisions given to Claude Code while merging the open pull requests
- Chair: Ahmad Ali A Algarni (group leader)
- Minute-taker: Ahmad Ali A Algarni
- Present: Ahmad Ali A Algarni
- Absent (with or without apology): Abdullah Alata, Ai Wei Han, Mazihang, Justin Valentino

These are leader decisions. Sixteen pull requests were open, none merged. The leader asked for them to be merged one at a time in a safe order. Three of them waited on him: #60 (ADR-17), #51 (P22) and #64 (README owners). He answered all three, and all sixteen were merged.

## Agenda

1. ADR-17: a separate admin "entrance" (#52, merged on 25 Nov) or a separate admin "app" (#60).
2. P22: who builds the admin.
3. The README owners in #64.
4. The order of the merges.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | ADR-17 is the version in #60: the admin dashboard is its own Flutter web app in a top-level `admin/` folder in this repository, with its own project, CI job and address, sharing the API contract and the brand tokens with the public app, not code. Abdullah proposed it on 26 Nov 2026 and the group leader agrees, so both decision makers agree and ADR-17 is Accepted. The "entrance" wording merged in #52 is replaced by #60 | ADR-17, ADR-13, ADR-14, FR-24, NFR-05 | Group leader; Abdullah Alata (proposer) |
| D2 | P22 is confirmed as proposed in the web-build minutes of 18 Nov 2026 (D2): Abdullah builds the admin dashboard screens; the group leader builds admin sign-in, the authenticator code, the admin role check on the server and the seed for the first super admin. Because of D1, the dashboard screens live in `admin/`, not in `app/lib/features/admin/` as that meeting's action A2 proposed | ADR-14, ADR-17, FR-24, NFR-05, `docs/admin-scope.md` | Group leader |
| D3 | The README owners named in #64 are accepted, and the question of who does the web work is closed as #64 closes it | README "Team and roles" | Group leader |
| D4 | The sixteen pull requests were merged in this order, each one checked as still clean against `main` before its merge, with CI green on `main` after each: the API security fixes #54, #55, #56, #57, #62; the app fixes #61, #63; Direction A #69, #70, #71, #72, #73; the records #65; then, after the answers above, #60, #64, #51 | — | Group leader |

Merging #65 records D-18 and D-19 as proposals. It does not decide them: D-08 to D-19 stay Open in `docs/decisions-pending.md`.

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Move the admin code merged in #51 from `app/lib/features/admin/` to a new Flutter project in `admin/`, re-home the widgets #51 added (`GcTableCard`, `GcEmptyCard`, the check option on `GcChip`), add an "Admin (Flutter)" CI job and a `/admin/` line in `.github/CODEOWNERS` (ADR-17, Consequences) | Abdullah Alata | Before the next admin piece (the case page) | Open |
| A2 | Amend ADR-13, register §1 and the ADR-13 and ADR-14 rows of register §9, `docs/admin-scope.md` and the C4 L2 diagram for the separate admin app (ADR-17, Consequences) | Abdullah Alata (register owner) | TBC | Open |
| A3 | Build admin authentication for the admin app: sign-in only there, the public log-in refusing ADMIN and SUPER_ADMIN accounts, the admin origin in `CORS_ORIGINS`, short admin sessions, the second authenticator prompt, audited admin sign-ins and the super admin seed (ADR-17 points 3 and 6 to 8; web-build minutes A3) | Ahmad Ali A Algarni | TBC | Open |

## Open questions carried forward

- The exact admin session length and when the authenticator code is asked again (ADR-17 point 7, TBC).
- How many Admins there are and from which networks, for the allowlist (ADR-17 point 4, TBC).
- The wider admin scope (P23) is still not answered.

## Next meeting

- Date: TBC
- Agenda items: P23, D-08 to D-19.
