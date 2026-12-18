# Minutes: sign-up and login decisions (FR-01, FR-02)

- Date and time: 16 Nov 2026
- Place / platform: decisions given to Claude Code during the build
- Chair: Ahmad Ali A Algarni (group leader)
- Minute-taker: Ahmad Ali A Algarni
- Present: Ahmad Ali A Algarni
- Absent (with or without apology): Abdullah Alata, Ai Wei Han, Mazihang, Justin Valentino

These are leader decisions, taken while building sign-up and login.

## Agenda

1. Open points for sign-up and login (FR-01, FR-02).

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | Claude drafts the identity tables (users, student_profiles, poster_profiles, universities, consent_records); Abdullah reviews them against his ERD | M1, D-05 | Group leader |
| D2 | Students confirm the university email with a 6-digit code, valid 10 minutes, on a new "Confirm your email" screen built from the brand (no Figma screen exists) | FR-02 | Group leader |
| D3 | A student email must match the chosen university's email domain or a subdomain of it. Start with 14 universities; every domain is [VERIFY] (OI-10) | FR-01, FR-02 | Group leader |
| D4 | 5 wrong passwords lock the email for 15 minutes | FR-02, NFR-05, screen 30b | Group leader |
| D5 | On web, the refresh token is an httpOnly cookie; on mobile, the phone's secure storage | ADR-13, NFR-05 | Group leader |
| D6 | Sign-in library: `@nestjs/jwt` with our own guard; passwords hashed with Argon2id | ADR-03, NFR-05 | Group leader |
| D7 | Forgot password is included now: an emailed 6-digit code, then a new password (no Figma screen exists) | FR-02 | Group leader |
| D8 | The login screen says "Email", not "University email", because posters log in there too | Screen 30 | Group leader |
| D9 | A login lasts 30 days, renewed on each use (refresh token); the access token stays 15 minutes | NFR-05 | Group leader |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Review the identity tables (`api/prisma/schema/identity.prisma`) against the ERD | Abdullah Alata | TBC | Open |
| A2 | Check each university email domain in `api/prisma/seed.ts` (OI-10) | TBC | TBC | Open |
| A3 | Add Figma frames for "Confirm your email" and "Reset your password", or accept the built screens | Abdullah Alata | TBC | Done, 18 Nov 2026: built screens accepted (`2026-11-18-ui-ux-confirmations.md` D1); the frames are drawn later |
| A4 | Write the terms and privacy policy pages that the sign-up checkbox refers to | TBC | TBC | Open |

## Open questions carried forward

- Who pays the payment gateway's processing fee (D-01, poll in the group chat)?

## Next meeting

- Date: TBC
- Agenda items: A1–A4.
