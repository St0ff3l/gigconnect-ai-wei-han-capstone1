# Minutes: verification, profile and post-a-job decisions (FR-03 to FR-07)

- Date and time: 16 Nov 2026
- Place / platform: decisions given to Claude Code before the build
- Chair: Ahmad Ali A Algarni (group leader)
- Minute-taker: Ahmad Ali A Algarni
- Present: Ahmad Ali A Algarni
- Absent (with or without apology): Abdullah Alata, Ai Wei Han, Mazihang, Justin Valentino

These are leader decisions, taken before building verification (FR-03 to FR-05), the profile (FR-06) and posting a job (FR-07). The leader asked for all three features to be built, one pull request each.

## Agenda

1. Open points for verification (FR-03, FR-04, FR-05).
2. Open points for the profile (FR-06).
3. Open points for posting a job (FR-07).

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | Build verification, the profile and posting a job next, in that order. `docs/handover.md` reaches `main` inside the first of these pull requests | FR-03 to FR-07 | Group leader |
| D2 | The eKYC and SSM checks run against mock providers for now. Both sit behind ports. The mock approves normal uploads; named test files give "rejected" and "unclear" results. The real providers plug in later | FR-03, FR-04, NFR-10, D-06, OI-01 | Group leader |
| D3 | SSM follows the Figma design (screen 19): it is optional. An approved ID and selfie are enough to publish; an approved SSM number adds the "SSM verified" badge. BR-02 is reworded | BR-02, FR-04, screen 19 | Group leader |
| D4 | The verification screen gets a required tick for explicit consent to the selfie face match. It is stored in `consent_records` as its own purpose. The wording is not in the Figma design | NFR-06, FR-03, FR-04, OI-03 | Group leader |
| D5 | International compliance: the University International Office gets an emailed one-time link, valid 14 days. The page shows the student's name, university and student email, with "Confirm" and "Cannot confirm". Each university carries an international-office email (development values now; real ones are [VERIFY]). With no email on file the case waits for an Admin | FR-05, BR-01 | Group leader |
| D6 | Verification limits: 3 automatic tries per check, then the user can ask for one human review (admin scope A1). A student ID approval lasts 12 months; an identity approval does not expire. Photos are JPEG or PNG, up to 10 MB | FR-03, FR-04, ADR-14 | Group leader |
| D7 | The profile gets an AI chat for students. It asks a few questions, then proposes skills and a short "About me"; the student confirms before anything is saved. The leader chose this over a plain fixed list after being told it touches the client's "No advanced AI" limit | FR-06, register §1, ADR-10 | Group leader |
| D8 | The AI chat calls the Claude API, behind a port. Tests use a mock. Without an API key the app falls back to the normal edit form. The key lives in `api/.env` and is never committed | FR-06, NFR-10 | Group leader |
| D9 | The AI chat is for students only. Skills still come from a fixed list, so matching stays rule-based (ADR-10). Posters use the normal form | FR-06, FR-08, ADR-10 | Group leader |
| D10 | Maps provider: OpenStreetMap, behind a maps port. No API key or billing account | FR-07, FR-08, NFR-10 | Group leader |
| D11 | The Short-term / Long-term toggle stays as in Figma, but Long-term cannot be selected and shows "Coming soon". Only short-term jobs can be posted until FR-22 | FR-07, FR-22, D-02, screen 21 | Group leader |
| D12 | Job categories are the post-a-job list: Food and retail, Events, Tutoring, Other. The filter sheet (screen 32) will be built to match | FR-07, FR-08, screens 21 and 32 | Group leader |
| D13 | Job limits: pay RM5 to RM200 per hour; 1 to 12 hours; the start is at least 2 hours from now and at most 90 days ahead; 1 to 10 spots. A poster can edit a job until the first application arrives, then only cancel it | FR-07 | Group leader |
| D14 | Tables for verification, the profile and jobs: Claude drafts them from the register's names; Abdullah reviews them against his ERD (the same arrangement as sign-up decision D1) | M1, M2, M3, D-05 | Group leader |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Review the verification, profile and jobs tables in `api/prisma/schema/` against the ERD | Abdullah Alata | TBC | Open |
| A2 | Choose the real eKYC provider and its confidence threshold, and replace the mock adapter | Ai Wei Han | TBC | Open |
| A3 | Find each university's international-office email and replace the development values | TBC | TBC | Open |
| A4 | Tell the client and the supervisor about the AI profile chat (D7) and get it accepted against "No advanced AI"; update register §1 and ADR-10 with the outcome | Ahmad Ali A Algarni (group leader) | TBC | Open |
| A5 | Create an Anthropic API key for the AI profile chat and add it to `api/.env` on each development machine | Ahmad Ali A Algarni (group leader) | TBC | Open |
| A6 | Check the legal minimum wage that applies to part-time student work, so the RM5 pay floor (D13) can be confirmed or changed | TBC | TBC | Open |
| A7 | Reword BR-02 in the register for D3 | Abdullah Alata (register owner) | TBC | Done, 18 Nov 2026 (BR-02, FR-04 and the two SSM mentions in the register §1 and §2; the README scope line) |

## Open questions carried forward

- Who pays the payment gateway's processing fee (D-01, poll in the group chat)?
- Does the AI profile chat send personal data to a processor outside Malaysia, and on which PDPA s.129 ground (OI-06)?

## Next meeting

- Date: TBC
- Agenda items: A1 to A7.
