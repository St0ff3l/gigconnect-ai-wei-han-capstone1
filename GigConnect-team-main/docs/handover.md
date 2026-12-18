# Handover: project state, how to review, what is pending

Last updated: 3 Dec 2026 (changes from 20 Nov 2026 to `main` at `5845714`), by Abdullah Alata. Sections 3 to 7 keep the group leader's text from 20 Nov, with the corrections and additions marked "(updated 3 Dec 2026)". The browse-jobs decisions of 20 Nov 2026 were added on 10 Dec 2026 by the group leader's Claude Code session. On 10 Dec 2026 a Claude Code session also merged the sixteen open pull requests and recorded the leader's answers on ADR-17 and P22 (section 3, "Changes on 10 Dec 2026"). Later the same day the group leader's Claude Code session built browse jobs (PR #77, "Browse jobs session (10 Dec 2026)").

This is the starting point for anyone (a teammate or a new AI session) picking up GigConnect. It says where the project stands, how to check the work, and what is still open. It points to the source files rather than repeating them. If this file and a source file disagree, the source file wins: `architecture/00-decision-register.md` for requirements and architecture, `docs/minutes/` for decisions.

Update this file at the end of every working session: the "Where things stand" table and its session notes, the pending list and the future work.

## 1. Read first (in this order)

1. `README.md`: scope, team and roles, development setup, branch and pull request rules.
2. `architecture/00-decision-register.md` (v1.2): requirements FR-01 to FR-24, business rules BR-01 to BR-14, NFRs, modules M1 to M9 (§3), ADR summaries (§9).
3. `architecture/adr/ADR-000-index.md`, then ADR-13 (Flutter), ADR-14 (light admin role) and ADR-15 (development stack). ADR-02 and ADR-09 are superseded.
4. `docs/admin-scope.md`: what the Admin and super admin can do. An extension is proposed and not agreed (`docs/minutes/2026-11-18-admin-scope-extension.md`).
5. `docs/minutes/`: every decision taken so far. `2026-11-16-pending-decisions.md` (D-01 to D-07), `2026-11-16-sign-up-and-login.md`, `2026-11-16-verification-profile-and-jobs.md` (verification, profile, posting a job), `2026-11-18-ui-ux-confirmations.md` (the designer's answers), and `2026-11-18-web-build-and-admin-split.md` and `2026-11-18-admin-scope-extension.md` (each holds a proposal that waits for the leader), and `2026-11-20-browse-jobs.md` (browsing jobs: D1 to D19, all decided).
6. `docs/open-items.md`: claims still to check against a primary source (OI-01 to OI-14).
7. `branding/guidelines.md` and `branding/tokens.json`: the brand. The app's colours, spacing and type come from `tokens.json` only.
8. `design/ui-rules.md` and `design/ui-reference/`: the layout rules for every screen (UI-01 to UI-15) and the 23 reference screens they come from. Decided in `docs/minutes/2026-11-17-ui-redesign.md`.

## 2. Working rules for this project

- **The group leader decides.** Ahmad Ali A Algarni is group leader and project manager. Before any significant choice (data model, security numbers, libraries, scope added, wording that differs from the Figma design), list the options with a recommendation and ask him. His answer is final. Record it in `docs/minutes/` as a leader decision. Small implementation details can be chosen and reported afterwards.
- **No direct pushes to `main`.** One pull request per concern, Conventional Commits, and the pull request template (what changed, what was verified, what is still unverified). See README "Branch and pull request rules".
- **No personal data** in files or commits. `.env` is never committed; `.env.example` holds development values only.
- **Individual Chapter 3/4 material stays out of the repository** (register §12). Abdullah's ERD, API design and test design are his. The Prisma schema in `api/prisma/schema/` is code, but it amounts to part of the physical data model: do not copy it into anyone else's report.
- **No outside material without asking.** Do not search or copy from the leader's other projects, private notes or company work. Ask first.
- **Say what was not verified.** Every pull request and report lists what was checked and what was not.
- **Screens follow the UI rules.** Every new screen, and any screen that is rebuilt, follows `design/ui-rules.md` and looks like the closest screen in `design/ui-reference/`. The pull request names that reference screen and carries the checklist from the rules file. A change to a rule is a leader decision.

## 3. Where things stand

| Item | State |
| --- | --- |
| Decisions D-01 to D-07 | All closed by leader decision, 16 Nov 2026 (PR #9). Only sub-question open: who pays the gateway fee |
| Diagrams 01 to 04 | Updated for the Admin actor, Flutter and Firebase Cloud Messaging; PNGs re-exported (PR #10). Diagram 03 shows the SSM check as optional (PR #26). Diagrams 01 to 03 now draw the whole agreed admin scope and, in amber and labelled "(proposed)", the proposed extension (PRs #38 to #40). **Their PNGs are not re-exported yet, and diagram 04 has not had this update** (P24) |
| Admin scope | Agreed (PR #11), and unchanged since. Abdullah proposes an extension; it waits for the leader (P23). The admin screens are designed in Figma: 96 frames, A01 to A48 with their states; A20 to A48 belong to the proposal |
| Register | BR-02 and FR-04 say the SSM check is optional and only adds the badge (PR #23). The AI profile chat is still not in the register (P15) |
| Repository rules | A ruleset is active on `main` with an empty bypass list (README "Enforcement", PR #27) |
| Admin app (updated 10 Dec 2026) | ADR-17 is Accepted: the admin dashboard is a separate Flutter web app in `admin/`. The first admin piece (#51) is on `main` but still in `app/lib/features/admin/`; it moves to `admin/` next (minutes 2026-12-10, A1) |
| Web build | The mobile app and the website come from the one Flutter codebase, built together (web-build minutes D1, 18 Nov 2026) |
| Phase 1 skeleton | Merged (PR #12): API, Flutter app, Docker Compose, CI |
| Sign-up and login (FR-01, FR-02) | On `main` (PR #13) |
| Verification (FR-03, FR-04, FR-05) | On `main` (PR #14) |
| Profile (FR-06) | On `main` since PR #17. PR #15 itself was merged into `feat/verification`, its stacked base |
| Post a job (FR-07) | On `main` since PR #17. PR #16 itself was merged into `feat/profile`, its stacked base |
| Fix after PR #16 | Commit `ee882dc`: the "Post a job" button stays on the poster's Me tab, and the job page labels are wider. On `main` since PR #17 |
| UI redesign and rules | Approved by the leader on 17 Nov 2026. `design/ui-rules.md` and `design/ui-reference/` hold the rules and the 23 reference screens. Figma has a page "Screens: v2 redesign" with 19 frames redrawn to the rules; the original frames stay on their pages (`design/figma-links.md`) |
| Rebuild to the new design | **Post a job and verification are rebuilt**, on `main` since PRs #19 to #21 (poster home, the three steps, the job page; the verify, result, verified, SSM and status screens, and the international office's page). **Every other built screen still uses the old layout**: welcome, account type, sign-up, log in, the Me tab, edit profile, the AI chat, the student home |
| Browse jobs (FR-08, FR-09) | **PR #77 open (draft), 10 Dec 2026**: radius search, list, filters and job detail, API and app. The map screen is the next pull request (D4). See "Browse jobs session (10 Dec 2026)" |
| Everything from FR-10 on | Not started. Module folders exist in `api/src/modules/` with no code |

### What the last session did (16 to 17 Nov 2026)

1. Found PR #13 already merged, and that `docs/handover.md` had missed that merge. The file now travels in PR #14.
2. Asked the leader 14 decision points and recorded the answers in `docs/minutes/2026-11-16-verification-profile-and-jobs.md` (D1 to D14, actions A1 to A7).
3. Built verification (PR #14), the profile with the AI profile chat (PR #15) and posting a job (PR #16): API, app screens, tests and docs for each. CI is green on all three.
4. Clicked through the web build in headless Chrome against the running API. That found one bug the tests had missed (a new poster landed on home instead of verification); it is fixed and has a test.
5. Took 23 screenshots of the built screens and published them as a gallery: https://claude.ai/artifact/NWfitcyTfPJob7stDRfZ7B. The page is private to the group leader until he shares it, and it is a snapshot of 17 Nov 2026, not a live view.
6. Left the register untouched. Two decisions now disagree with it and wait for its owner: SSM is optional (BR-02, P18) and the AI profile chat (register §1 and ADR-10, P15).

7. Found, on 17 Nov 2026, that the stacked merges did not reach `main` (below), and opened the pull request that fixes it (P1).

**Getting profile and post a job onto `main`.** The leader asked for verification, the profile and posting a job to be built one after the other, one pull request each (minutes D1), so the branches were stacked: each pull request's base was the branch before it. On 16 Nov 2026 all three were merged within 30 seconds of each other. #14 went into `main`, but #15 and #16 were still pointed at their stacked bases (`feat/verification`, `feat/profile`), so their merges landed on those branches. Branch `feat/post-a-job` holds all of it: the profile, post a job, the fix and this file. The pull request from `feat/post-a-job` into `main` brings it in (P1). Until that is merged, `main` has the API and app only up to verification.

Lesson for stacked pull requests: merge one, wait until GitHub retargets the next one onto `main` (or retarget it by hand), then merge that one.

None of PRs #13 to #16 received a review or a comment before merging; the group leader merged each one.

PR #17 (`feat/post-a-job` into `main`) was merged on 17 Nov 2026, so `main` now holds the profile and post a job. The three stacked branches still exist on GitHub.

### UI redesign session (17 Nov 2026)

1. The leader asked for the 23 built screens to be redesigned from Mobbin examples and shown before and after. The page is private to him: https://claude.ai/artifact/E9VJvtfDoVU1hUwiEqB23B.
2. He approved the redesign, including a new header, and asked for it to become the rule for new screens. Decisions D1 to D3 are in `docs/minutes/2026-11-17-ui-redesign.md`.
3. Added `design/ui-rules.md`, `design/ui-reference/` (the mock-ups as HTML and PNG), a note in `branding/guidelines.md` and a line in the pull request template (PR #18, merged).
4. Rebuilt the post-a-job flow to the reference, with the leader's decisions D4 to D7: the poster home, the three steps and the job page, and the shared widgets they need. The API did not change.
5. Clicked through the rebuilt post a job in a browser against the API and fixed the faults it showed (PR #20).
6. On 18 Nov 2026 the leader set the order for the rest (D8) and approved four changes for verification (D9 to D12). Rebuilt verification to the reference and clicked it through in a browser against the API. The API did not change.
7. PRs #20 and #21 were merged on 18 Nov 2026.

### Changes since the verification rebuild (18 to 20 Nov 2026)

PRs #22 to #40 are all from Abdullah, and all merged. They change documents, diagrams and one logo file. **No app or API code changed**, so the build is where PR #21 left it.

| PR | What changed |
| --- | --- |
| #22 | The reversed lockup, `branding/logo/gigconnect-lockup-reversed.svg`, checked against the Figma component. The welcome screen does not use it yet |
| #23 | Register: BR-02, FR-04 and the two SSM mentions in §1 and §2 say the SSM check is optional (leader decision D3 of 16 Nov 2026). The README scope line follows |
| #24, #28 to #32 | `design/figma-links.md` lists the pages of the Figma file: the design system additions, the floating bottom nav, the page "Screens: v2 redesign" and the admin screens |
| #25 | Minutes `2026-11-18-ui-ux-confirmations.md`: the built "Confirm your email", "Reset your password" and job page are accepted as they are (D1), and post a job keeps paid hours separate from the times (D2). The frames were drawn from the built screens the same day |
| #26 | Diagram 03 shows the SSM check as optional; page 2 re-exported |
| #27 | README: the ruleset on `main` is active, and the "Unenforced repository rules" risk is closed |
| #33 | Minutes `2026-11-18-web-build-and-admin-split.md`: the leader's answer that mobile and website are one build (D1), and Abdullah's proposal for who builds the admin (D2, not confirmed) |
| #34 to #37 | Minutes `2026-11-18-admin-scope-extension.md`: Abdullah's proposal to add admin features beyond the agreed scope (D1, D2, not confirmed), and the 96 admin frames recorded in `docs/admin-scope.md` and `design/figma-links.md` |
| #38 to #40 | Diagrams 01, 02 and 03: the agreed admin scope drawn completely (super admin, authenticator code, suspending a job, human review), and the proposed extension in amber. PNGs are to follow in one later pull request with diagram 04 |

Two proposals wait for the leader, and nothing in them is agreed until he answers:

1. **Who builds the admin** (web-build minutes D2). Abdullah builds the admin dashboard screens in the web build, in `app/lib/features/admin/`. The leader builds admin sign-in, the authenticator code, the admin role check on the server and the seed for the first super admin.
2. **A wider admin scope** (admin-scope-extension minutes D1 and D2). Verification evidence on a case, job, booking and payment pages, data requests, master data, appeals, support requests and the Admin's own account, each "designed only" until built. The minutes list open questions that come with it: what is kept when a person asks to delete their data, who handles a failed payment, where support requests go, and what an Admin may confirm for a compliance case.

### Changes from 20 Nov to 3 Dec 2026 (updated 3 Dec 2026)

Merged into `main` (merge commits; source: `git log --first-parent` on `main`):

| Date | PR | What changed |
| --- | --- | --- |
| 21 Nov | #43 | Minutes `2026-11-20-admin-design-choices.md`: design choices for the admin diagrams (super admin drawn as a line in the Admin box; audit log export streamed by the API; case claim is advisory). Proposed, not yet confirmed by the group leader |
| 21 Nov | #44 | The AI profile chat's language-model provider added to register §2 (branch `docs/ai-chat-provider-and-design-choices`); design choices recorded |
| 23 Nov | #45 to #49 | Justification fixes to diagrams 01 to 04; the chat questions named in diagram 04 |
| 24 Nov | #50 | PNGs of diagrams 01 to 04 re-exported (`architecture/png/`, 11 pages) |
| 25 Nov | #52 | ADR-17 "A separate entrance for the admin dashboard" (Proposed) |
| 25 Nov | #53 | Repository hygiene: local services bound to localhost, read-only CI token, code owners for `api/` and `app/` |
| 25 Nov | #58 | Decisions D-08 to D-17 raised by the security review, all Open (`docs/decisions-pending.md`) |
| 3 Dec | #66 | README role row for Abdullah Alata changed to "application security and safety". [to confirm: the correct wording] |

No API or app code has been merged since 18 Nov 2026. The last feature commit on `main` is `c632db7` (18 Nov 2026).

**Open pull requests on 3 Dec 2026, not merged** (all from the `alata-9` account; all merged on 10 Dec 2026, see below):

| PR | Area | Title (short) | Notes |
| --- | --- | --- | --- |
| #51 | app (21 files) | Admin shell and verification review queue | The admin build (ADR-14) starts here. Waits for P22 |
| #54 | api (5) | Refuse unsafe production settings; mock providers off by default | Security |
| #55 | api (6) | Check the account on every request; atomic code tries with a daily cap | Security |
| #56 | api (7) | Rate-limit the public auth and compliance routes; security headers | Security |
| #57 | api (7) | Refuse unsafe names; cap photo upload links; 409 on a doubled human review | Security |
| #60 | architecture (3) | ADR-17 proposes a separate admin **app** | **Conflicts with merged #52**, which says "entrance". See decision below |
| #61 | app (4) | One shared token refresh; sign out when the API ends the session | Fix |
| #62 | api (1) | Seed the stand-in international office addresses only outside production | Fix |
| #63 | app (4) | Show the name GigConnect on web, Android and iOS | Chore |
| #64 | README (1) | Name the owners of `api/`, `app/` and `docker-compose.yml`; close the web-developer question | Depends on the group's answer on web work |
| #65 | docs (1) | Proposes D-18 (account deletion and retention) and D-19 (NFR-11 checks) | Proposed, not decided |

**Decision needed from the group leader:** ADR-17 is in two versions. #52 (merged) says "entrance"; #60 (open) says "app". Choose one, then close the other PR. (Updated 10 Dec 2026: decided. The leader chose "app", and #60 is merged.)

**Not yet decided:** D-08 to D-19 are open. D-18 and D-19 are proposed in #65 and have no minutes.

### Changes on 10 Dec 2026

The group leader asked for the sixteen open pull requests to be merged one at a time in a safe order. Each was checked as still clean against `main` before its merge, and CI on `main` passed after every merge. Decisions and actions are in `docs/minutes/2026-12-10-admin-app-and-pr-queue.md`.

| Order | PRs | What |
| --- | --- | --- |
| 1 | #54, #55, #56, #57, #62 | API security fixes and the production-only seed fix |
| 2 | #61, #63 | App: one shared token refresh; the name GigConnect on web, Android and iOS |
| 3 | #69, #70, #71, #72, #73 | Direction A records, colours, logos, app icons and UI rules |
| 4 | #65 | D-18 and D-19 proposed (still Open) |
| 5 | #60, #64, #51 | After the leader's answers: ADR-17 as a separate admin app (D1), the README owners (D3), the admin shell and review queue (D2) |

This is the first API and app code merged since 18 Nov 2026. Nobody ran the app or clicked through these changes in a browser; the only check was CI. PR #75 (browse-jobs minutes, from `rnl180`) was opened during the merges and is not part of this batch.

### Browse jobs session (10 Dec 2026)

1. Read the handover, the register, the browse-jobs minutes, ADR-05/06/07/15 and the UI rules; found that #54 to #57 had merged and that the shared widgets were waiting for #70 and #73.
2. Put the five open browse points and two build points to the leader, then seven more after reading the Figma frames. All answered the same day: D5 to D19 in `docs/minutes/2026-11-20-browse-jobs.md` (PR #75, merged).
3. Read the Direction A Figma variables (light mode). They match `branding/tokens.json`; the leader asked for the colours only, light mode only (D12).
4. Built the API (migration, radius search, detail, area from the address search, the 10,000-job seed and the NFR-01 measurement) and the app (student home, filter sheet, job detail, location). PR #77.
5. Rendered the new screens with the real fonts and clicked them through in headless Chrome against the real API. The click-through found one fault (the filter button had no tap action for screen readers); it is fixed.
6. **Another Claude Code session worked in the same folder at the same time.** It created the branch `docs/admin-app-decisions-10-dec` in the main working tree on top of the browse API commit, and one app commit of this session landed on that branch by accident (`9a98b3b`). The work was copied to `feat/browse-jobs`; `docs/admin-app-decisions-10-dec` still carries `9a98b3b` on top of its own `d5e7d38` and needs `git reset --keep d5e7d38` by whoever owns it, and its base includes the browse API commit (P29). Lesson: when two sessions work on one repository, each uses its own `git worktree`.

## 4. What has been built

### Stack (ADR-13, ADR-15)

- **API** (`api/`): NestJS 12 (ESM, Vitest, oxlint), Prisma 7.10.1 with the `pg` adapter, one schema file per module in `api/prisma/schema/`, PostgreSQL 16 + PostGIS 3.5, Redis 7 (ioredis), email through an abstract `Mailer` port (SMTP to Mailpit in development). OpenAPI 3.1 is exported to `api/openapi.json`.
- **App** (`app/`): Flutter 3.47.2 for web, Android and iOS. flutter_bloc for state, go_router for routes, dio for HTTP, flutter_secure_storage for the phone's token, google_fonts for Fredoka and Plus Jakarta Sans (font files are not stored in the repository, per the brand guideline).
- **API client:** generated from `api/openapi.json` by swagger_parser into `app/lib/api/generated/`. Do not edit it by hand.
- **Brand tokens:** `app/tool/gen_tokens.dart` turns `branding/tokens.json` into `app/lib/core/theme/tokens.g.dart` and copies the logos. Do not edit the generated file by hand.
- **Files:** a private S3-compatible bucket through `@nestjs/storage` (ADR-08). The app asks the API for a pre-signed URL and sends the file straight to the bucket. Inject `StorageDisk` in the API.
- **Audit log:** `AuditService.record(tx, entry)` writes `platform.audit_logs` inside the caller's transaction. A database trigger refuses UPDATE, DELETE and TRUNCATE (NFR-12).
- **Errors:** the API throws `apiError(status, code, message)` (`api/src/platform/http/api-error.ts`); the app reads them as `ApiFailure` (`app/lib/core/api/api_failure.dart`).
- **AI profile chat:** the `ProfileAssistant` port in `api/src/modules/identity/profile/assistant/`, with a Claude API adapter (`@anthropic-ai/sdk`) and a mock. `PROFILE_ASSISTANT` in `api/.env` picks `off`, `mock` or `claude`.
- **Maps:** the `MapsProvider` port in `api/src/platform/maps/`, with an OpenStreetMap (Nominatim) adapter and a mock. `PlacesService` caches each search for 24 hours and keeps to one provider request a second. `MAPS_PROVIDER` in `api/.env` picks `openstreetmap` or `mock`.
- **Money and time in the app:** `formatRm(sen)` writes `RM96.00` (`app/lib/core/format/money.dart`); `KlTime` reads and shows Kuala Lumpur time whatever the phone's zone (`app/lib/core/format/kl_time.dart`). The API stores sen and UTC.
- **App dependencies:** `app/lib/core/app_dependencies.dart` holds every repository and the photo picker. Tests pass fakes through it (`app/test/support/pump_app.dart`).
- **Local services:** `docker-compose.yml` at the root. Host ports are **5433** (database), **6380** (Redis) and **9002** (file bucket, MinIO; console on 9003), so they do not clash with local installs. Mailpit inbox: http://localhost:8025.
- **CI** (`.github/workflows/ci.yml`): API lint, typecheck, unit tests, build, OpenAPI drift check, migrations, seed, MinIO start, end-to-end tests; app token check, client drift check, format, analyze, tests.

### Shared screen widgets (`app/lib/core/widgets/`)

Use these for every screen (`design/ui-rules.md`). The rule each one carries is in its doc comment.

| Widget | For |
| --- | --- |
| `GcTaskScaffold` | A screen with a back or close button: the plain bar, an optional step count and progress, the headline, and the main button fixed at the bottom (UI-01, UI-02, UI-04) |
| `GcTabScaffold` | A main tab: the mint band with a title, a status chip and an optional summary card, the sheet and the floating nav (UI-01) |
| `GcHeaderScaffold` | The old header. Still used by the screens not rebuilt yet; do not use it for new screens |
| `GcButton`, `GcSmallButton` | Primary, secondary, tertiary and destructive buttons, with an optional icon; the 40-high ink button for a row or a card (UI-02, UI-03) |
| `GcStatusChip` | A state as a chip with a word and an icon (UI-05). `showIcon: false` where something beside it already shows the icon |
| `GcListRow` | A row in its own white card: icon tile, title, subtitle, an optional state chip, and a chevron only when it opens something (UI-09) |
| `GcReceiptCard`, `GcMoneyCard` | Amounts in one receipt; the ink card for a total on a detail page (UI-07) |
| `GcTextField` | A field with its label above, a leading icon or a unit inside, and "Optional" (UI-08) |
| `PlaceSearchField` | Address search; the chosen place becomes a card with "Change" (UI-08) |
| `GcOptionCard` | One of a few options, with a "Coming soon" state (UI-10) |
| `GcChip`, `GcAddChip` | Chips with an optional icon; the dashed "Add" chip |
| `GcDashedBorder`, `GcDashedLine` | The dashed outline and the receipt's divider |

### Phase 1 (PR #12, merged)

Welcome screen and account-type screen (with a help sheet), the theme built from brand tokens, `GcButton` and `GcIconButton`, the `/health` endpoint, nine empty module folders.

### Sign-up and login (PR #13, merged)

Decisions D1 to D9 in `docs/minutes/2026-11-16-sign-up-and-login.md`. In short:

- Students sign up with a university email that must match the chosen university's domain or a subdomain of it. A 6-digit code (10 minutes, 5 tries, 60 s between resends) confirms the email.
- Posters sign up without a university; a business name makes the account a business poster.
- PDPA consent is recorded with the account in the same transaction, with `POLICY_VERSION`.
- Login: 5 wrong passwords lock that email for 15 minutes. Wrong-password errors return `attemptsLeft`.
- Forgot password: an emailed code, then a new password. Resetting signs the account out everywhere.
- Tokens: 15-minute access JWT; 30-day refresh JWT, usable once (its ID is spent in Redis). Reusing a spent refresh token signs the user out everywhere (`sessionVersion` goes up).
- Web gets the refresh token as an httpOnly, SameSite=Strict cookie on path `/v1/auth` (the app sends `X-Client: web`). Phones keep it in secure storage.
- Passwords hashed with Argon2id. Unknown emails are checked against a dummy hash so the response time does not reveal whether the account exists.

Where the code is:

| Part | Files |
| --- | --- |
| Tables | `api/prisma/schema/identity.prisma`, migration `api/prisma/migrations/20261116123939_identity_signup/`, seed `api/prisma/seed.ts` (14 universities) |
| API | `api/src/modules/identity/` (`auth/`, `universities/`), `api/src/platform/` (prisma, redis, mail, health, openapi), `api/src/configure-app.ts`, `api/src/main.ts` |
| API tests | unit `email-domain.spec.ts` and `health.controller.spec.ts`; end-to-end `api/test/auth.e2e-spec.ts`, `api/test/health.e2e-spec.ts` |
| App | `app/lib/core/auth/` (repository, session cubit, token store, failures), `app/lib/core/router/`, `app/lib/features/auth/`, `app/lib/core/widgets/` |
| App tests | `app/test/auth_test.dart`, `app/test/onboarding_test.dart`, `app/test/support/`; `app/test/integration/api_auth_repository_test.dart` runs only with `GC_API_IT=1` against a running API |

API routes (all under `/v1`): `GET universities`; `POST auth/sign-up/student`, `auth/sign-up/poster`, `auth/log-in`, `auth/refresh`, `auth/log-out`, `auth/email/verify`, `auth/email/resend`, `auth/password/forgot`, `auth/password/reset`; `GET auth/me`. Error codes are thrown with `authError()` in `auth.service.ts` and `access-token.guard.ts` (both in `api/src/modules/identity/auth/`) and handled in `app/lib/core/auth/auth_failure.dart`.

### Verification (PR #14, merged into `main`)

Decisions D1 to D6 and D14 in `docs/minutes/2026-11-16-verification-profile-and-jobs.md`. In short:

- A student uploads a student ID card and a selfie; a poster uploads an ID card and a selfie. Photos are JPEG or PNG, up to 10 MB. The user ticks an explicit consent to the selfie check, stored in `consent_records`.
- One submission opens one VerificationCase per check: STUDENT_ID and IDENTITY for a student, IDENTITY for a poster. A business poster can add SSM (number and certificate); it is optional and only adds the badge.
- The eKYC and SSM providers are **mocks** behind ports (`EkycProvider`, `SsmRegistry`). The mock approves everything except test input: a file name containing `reject` is rejected, one containing `unclear` goes to the admin queue; an SSM number ending `9999` is rejected, one ending `0000` goes to the admin queue.
- 3 automatic tries per check, then the user can ask once for a human review. That request is a new case waiting for an Admin.
- International students: once the two photo checks pass, the university's international office gets an email with a one-time link (14 days). The page shows the student's name, university and email, with "Confirm" and "Cannot confirm". No office email, or no answer in 14 days: the case waits for an Admin.
- A student ID approval lasts 12 months, then becomes EXPIRED. ID images are deleted from the bucket 30 days after the last decision that used them (BR-14); the row keeps the SHA-256 hash.
- Every case change is written to `audit_logs`.
- Other modules ask `VerificationStatusService.badges(userId)` for `verified` (BR-01, BR-02) and `ssmVerified`.

Where the code is:

| Part | Files |
| --- | --- |
| Tables | `api/prisma/schema/verification.prisma`, `platform.prisma`, migration `api/prisma/migrations/20261116155030_verification/` |
| API | `api/src/modules/verification/` (rules in `verification.rules.ts`, limits in `verification.constants.ts`, ports and mocks in `providers/`), `api/src/modules/identity/directory/`, `api/src/platform/` (storage, audit, http) |
| API tests | unit `verification.rules.spec.ts`; end-to-end `api/test/verification.e2e-spec.ts`; shared setup `api/test/support/test-app.ts` |
| App | `app/lib/features/verification/`, `app/lib/core/verification/`, `app/lib/core/widgets/` (`gc_info_card.dart`, `gc_status_chip.dart`) |
| App tests | `app/test/verification_test.dart`, `app/test/support/fake_verification_repository.dart`, `app/test/integration/api_verification_repository_test.dart` |

API routes (under `/v1/verification`): `GET` (summary); `POST documents`, `submit`, `ssm`, `human-review`; and, without login, `POST compliance/look-up` and `compliance/decide`. App routes: `/verification`, `/verification/ssm`, `/verification/status`, `/compliance?token=`.

Since the rebuild (18 Nov 2026, UI redesign minutes D9 to D12):

- `/verification` shows one of four screens from the summary: the form (photos to add), the result of a rejected try, "In review", or "You're verified". "Submit for verification" is disabled until both photos are uploaded and the consent is ticked; the consent is asked again on every try.
- The SSM number and certificate are on their own screen, `/verification/ssm`, opened from the "SSM verified badge" row. A rejected number stays on that screen with the reason.
- Verification's own widgets are in `app/lib/features/verification/`: `UploadRow` (a photo to add), `StatusRows` (results in one card, each with a chip), `ResultTile` (the icon at the top of a result).

### Profile (PR #15, merged into `feat/verification`; reaches `main` with P1)

Decisions D7 to D9 and D14 in `docs/minutes/2026-11-16-verification-profile-and-jobs.md`. In short:

- A student has up to 10 skills from a fixed list of 22 (seeded in `api/prisma/seed.ts`) and an "About me" of up to 300 characters. A poster has an optional business name and an "About" of up to 500 characters. A business name makes the account a business poster, as at sign-up; clearing it makes it an individual poster.
- Everyone can set a profile photo (JPEG or PNG, up to 5 MB). It lives in the private bucket and is shown through a pre-signed link that lasts 5 minutes.
- Once the IDENTITY check is approved, the full name is locked (`users.full_name_locked_at`): it was matched against the ID.
- **AI profile chat, students only.** The student answers a few questions; the assistant proposes skills (from the fixed list only) and an "About me". Nothing is saved until the student presses "Use this profile", which goes through the normal profile update. The API keeps no conversation: the app sends the whole chat each turn (up to 20 messages of up to 1,000 characters; 40 turns per student per hour).
- The assistant receives only what the student types and the names on the skills list. No name, email or other account data is sent.
- `PROFILE_ASSISTANT="claude"` needs `ANTHROPIC_API_KEY`. Without a key, or with `off`, the profile says `assistantAvailable: false` and the app shows the edit form only. `mock` gives canned answers and calls no model.
- The Me tab (screens 17 and 29) shows the three stat tiles with a dash: no reviews or completed gigs exist yet. The rows that lead to unbuilt screens (My applications, Reviews, My jobs, Payment method, Settings) are left out; "Edit profile" is a row on the Me tab instead.
- A floating bottom nav now wraps the signed-in screens, with the destinations built so far: Home and Me.

Where the code is:

| Part | Files |
| --- | --- |
| Tables | `api/prisma/schema/identity.prisma` (`skills`, `student_skills`, new columns on `users`, `student_profiles`, `poster_profiles`), migration `api/prisma/migrations/20261116161837_profile/` |
| API | `api/src/modules/identity/profile/` (limits in `profile.constants.ts`, the chat's port and adapters in `assistant/`) |
| API tests | unit `assistant/claude-profile-assistant.spec.ts`; end-to-end `api/test/profile.e2e-spec.ts` |
| App | `app/lib/features/profile/`, `app/lib/core/profile/`, `app/lib/core/media/`, `app/lib/core/widgets/` (`gc_bottom_nav.dart`, `gc_avatar.dart`, `gc_chip.dart`, `gc_list_row.dart`) |
| App tests | `app/test/profile_test.dart`, `app/test/support/fake_profile_repository.dart` |

API routes (under `/v1`): `GET skills`; `GET profile`, `PATCH profile`; `POST profile/photo/upload`, `PUT profile/photo`, `DELETE profile/photo`; `POST profile/assistant`. App routes: `/me`, `/me/edit`, `/me/assistant`.

### Post a job (PR #16, merged into `feat/profile`; reaches `main` with P1)

Decisions D10 to D14 in `docs/minutes/2026-11-16-verification-profile-and-jobs.md`. In short:

- A poster fills three steps (basics; when and where; pay and review). "Post job" saves the job as a DRAFT and then publishes it to OPEN. Publishing needs a verified poster (BR-02); an unverified poster keeps the draft and is sent to verification.
- Only SHORT_TERM jobs. The Long-term card shows "Coming soon" (two cards since 17 Nov 2026, D5) and the API refuses `LONG_TERM`.
- Limits: pay RM5 to RM200 per hour; 1 to 12 paid hours in half-hour steps, not longer than the shift; 1 to 10 spots; the shift is 1 to 12 hours long; a job is published (or an open job edited) only when it starts 2 hours to 90 days from now; up to 5 requirement chips of 40 characters. "Student ID verified" is always shown and not stored.
- Money: total per worker = rate × paid hours; platform fee 10% on top (BR-05); all in whole sen, halves rounded up. The same sum is in `api/src/modules/jobs/job-money.ts` and `app/lib/core/jobs/job_money.dart`; the API's is the one stored and returned.
- The location is picked from an address search (OpenStreetMap), which gives the name and coordinates. Coordinates must fall in a rough box around Malaysia. A poster can save an address on the profile; "Use my address" then fills the location.
- A poster can edit a draft or an open job, cancel either, and delete a draft. "No edits after the first application" (D13) is not enforced yet: applications do not exist.
- An open job whose start has passed becomes EXPIRED (a 5-minute timer; no bookings exist yet, so every such job has none).
- The poster home (screen 20) shows open jobs, spots to fill and drafts in one card, and "Your jobs" with Open, Drafts and Closed filters (D7). With no jobs it shows a "Post your first job" card instead. The money and applicant figures of the design are left out until payments and applications exist.

Where the code is:

| Part | Files |
| --- | --- |
| Tables | `api/prisma/schema/jobs.prisma`, address columns on `poster_profiles` in `identity.prisma`, migration `api/prisma/migrations/20261116163651_jobs/` |
| API | `api/src/modules/jobs/` (limits in `jobs.constants.ts`), `api/src/platform/maps/` |
| API tests | unit `job-money.spec.ts`; end-to-end `api/test/jobs.e2e-spec.ts` |
| App | `app/lib/features/jobs/`, `app/lib/core/jobs/`, `app/lib/core/format/`, `app/lib/core/widgets/place_search_field.dart` |
| App tests | `app/test/jobs_test.dart`, `app/test/format_test.dart`, `app/test/support/fake_jobs_repository.dart` |

API routes (under `/v1`): `GET jobs/mine`, `GET jobs/mine/:id`, `POST jobs`, `PUT jobs/:id`, `POST jobs/:id/publish`, `POST jobs/:id/cancel`, `DELETE jobs/:id`; `GET places?search=`. App routes: `/poster`, `/poster/jobs/new`, `/poster/jobs/:id`, `/poster/jobs/:id/edit`.

### Browse jobs (PR #77, draft)

Decisions D1 to D19 in `docs/minutes/2026-11-20-browse-jobs.md`. In short:

- Students only; a signed-out visitor sees no jobs; Apply stays locked until verified (D1).
- A student never receives the exact coordinates or the address before acceptance (D2). Each job has a fixed approximate point 200 to 500 m from the place (`job-location.ts`); the map point, the distance and the radius filter all use it, and distances are shown to 0.1 km (D13). The API selects only allowed columns (`COLUMNS` in `browse.service.ts`) and an end-to-end test checks the answers.
- The list shows OPEN jobs before their start (D8), nearest first, then by start time (D5). The order is one function, `api/src/modules/jobs/browse/job-ranking.ts`, for Ai Wei Han's rule to replace. The search takes the 200 nearest matches, ranks them and returns the first 50, with the total.
- Filters: 1, 3, 5, 10 or 25 km (10 by default), pay Any, RM12+ or RM15+, the four categories, a date window worked out in Kuala Lumpur days, "SSM verified only", and a title search (D6, D9, D15, D16).
- The line under a title is the business name and the area for a business poster, the area only for an individual poster (D14).
- The area comes from the address search (Nominatim suburb and town). Jobs posted before PR #77 have none and show "Area not given".
- Location: `geolocator` at low accuracy; refused or missing → the area search (D3). The place is kept in memory only (`BrowseOriginHolder`).

Where the code is:

| Part | Files |
| --- | --- |
| Tables | `area`, `approx_latitude`, `approx_longitude`, `approx_location` (generated, GiST) in `api/prisma/schema/jobs.prisma`; `address_area` in `identity.prisma`; migration `api/prisma/migrations/20261210064021_browse_jobs/` |
| API | `api/src/modules/jobs/browse/`, `api/src/modules/jobs/job-location.ts`, `areaOf` in `api/src/platform/maps/nominatim-maps.provider.ts`, `businessNames` in the identity directory, `ssmVerifiedAmong` and `ssmVerifiedUserIds` in `VerificationStatusService` |
| API tests | unit `job-location.spec.ts`, `nominatim-area.spec.ts`; end-to-end `api/test/browse.e2e-spec.ts`; NFR-01 `api/test/perf/browse.perf-spec.ts` with `api/prisma/seed-perf.ts` |
| App | `app/lib/features/browse/`, `app/lib/core/jobs/browse_repository.dart`, `app/lib/core/location/location_service.dart`, `GcInfoCard.safety`, `GcStatusTone.done` |
| App tests | `app/test/browse_test.dart`, `app/test/support/fake_browse_repository.dart` |

API routes (under `/v1`): `GET jobs/browse`, `GET jobs/browse/:id`. App routes: `/student` (the home), `/student/jobs/:id`.

## 5. How to run and check the work

Setup is in README "Development setup". The short version:

```sh
docker compose up -d
cd api && cp .env.example .env && pnpm install && pnpm db:migrate && pnpm db:seed && pnpm start:dev
cd app && flutter pub get && flutter run -d chrome --web-port 8080
```

Checks (the same as CI):

```sh
cd api && pnpm lint && pnpm typecheck && pnpm test && pnpm build && pnpm test:e2e
cd app && dart run tool/gen_tokens.dart --check && dart run swagger_parser --check && flutter analyze && flutter test
```

Integration tests against the real API (API running, Mailpit and the bucket up):

```sh
cd app && GC_API_IT=1 flutter test test/integration
```

Results on 17 Nov 2026 (branch `feat/post-a-job`): API 24 unit and 41 end-to-end tests pass; app 46 tests pass; `flutter build web` passes. On `feat/verification` both integration tests passed. In headless Chrome against the web build, with the real API: poster sign-up, uploads from the browser to the bucket, the rejected-result screen, the international office page, the Me tab, the AI chat with the mock assistant, accepting its suggestion, a profile photo upload, and posting a job through all three steps with a real OpenStreetMap address search all worked, and reloading the page kept the user signed in through the httpOnly cookie. Screenshots of those screens are in the gallery linked in section 3.

After the post-a-job rebuild (17 Nov 2026, branch `feat/ui-rebuild-post-a-job`): app 46 tests pass, `flutter analyze` is clean and `flutter build web` passes. The API was not touched and its tests were not run again.

Click-through of the rebuilt post a job (17 Nov 2026, evening, branch `fix/post-a-job-click-through`), in headless Chrome against the web build and the real API: log in, the empty poster home, the three steps with a real OpenStreetMap search, a pay rate that is too low and its correction, adding a requirement, posting, the posted banner, the job page, editing an open job, cancelling it, the three filters; then as a poster who is not verified: the refused post, the "Saved as a draft" screen, the draft on the home, editing it from the pencil, a refused post from the job page, deleting the draft, and a page reload that kept the session. All of it worked. Four faults were found and fixed in the same branch (U1). App: 48 tests pass.

Verification rebuild (18 Nov 2026, branch `feat/ui-rebuild-verification`): app 50 tests pass, `flutter analyze` is clean, `flutter build web` passes. In headless Chrome against the web build and the real API, with real uploads to the bucket: a poster's form, a selfie the mock rejects, the result screen, "Retake photos", the second consent, "You're verified", an SSM number the mock rejects and one it sends to the admin queue, "Post a job" from the verified screen, and the home showing "Verified"; then an international student's form, the status screen, "Build your profile" and back, the office's link from the Mailpit email, "No, cannot confirm", the used link refused, and the status "Not confirmed" with "Ask for a human review". All of it worked. The script is in a temporary folder, not in the repository.

Browse jobs (10 Dec 2026, branch `feat/browse-jobs`, PR #77): API 43 unit and 60 end-to-end tests pass; app 105 tests pass (2 skipped); `flutter build web` passes. NFR-01 with `pnpm test:perf` (500 searches over 10,000 jobs, one at a time, through the whole API in-process, on a MacBook): p50 5.5 ms, p95 11.3 ms, p99 17 ms, max 26.5 ms; the GiST index is used. Clicked through in headless Chrome against the real API with a simulated position in central Kuala Lumpur (log in, list, filters, detail). Not run on a phone.

**The Claude adapter has never called the real API.** No Anthropic API key was available. Its request shape is unit-tested against the SDK's types and a stand-in client only.

### Traps already hit

- `prisma migrate dev` no longer runs `prisma generate` in Prisma 7. `pnpm db:migrate` runs both; if you call Prisma directly, run `pnpm prisma generate` too.
- If the database container was created before `POSTGRES_DB: postgres` was set, Prisma reports drift from PostGIS's extra extensions. Fix: `docker compose down -v`, then migrate and seed again.
- After changing an API route or DTO: `pnpm openapi` in `api/`, then `dart run swagger_parser` in `app/`. Commit both or CI fails.
- After changing `branding/tokens.json`: `dart run tool/gen_tokens.dart` in `app/` and commit the generated file.
- Pin Prisma packages to 7.10.1; a plain install can pull an 8.0 release candidate.
- Android emulator: run with `--dart-define=API_BASE_URL=http://10.0.2.2:3000`.
- In zsh, a word starting with `=` is expanded; quote it.
- `api/.env` is not updated for you. When `api/.env.example` gains settings (the `S3_*`, `APP_WEB_URL`, `EKYC_PROVIDER` and `SSM_PROVIDER` lines came with verification), copy them over or the API will not start.
- `minio/minio` is no longer on Docker Hub. The compose file and CI use Chainguard's build (`cgr.dev/chainguard/minio`), which has only a `latest` tag.
- Ports 9100 and 9101 are taken by Dart's tooling on a development machine; the bucket uses 9002 and 9003.
- GoRouter's redirect does not see a screen that was opened with `push`: it gets the location underneath. A screen that must lead somewhere after a session change calls `router.go(...)` itself (see `poster_sign_up_page.dart`).
- Widget tests did not catch that last point; a real browser did. To click through the web build without a person, and to retake the screenshots:
  1. Run `flutter build web`, serve `app/build/web` with `python3 -m http.server 8080`, and start the API on port 3000.
  2. Start Chrome with `--headless=new --remote-debugging-port=<port> --enable-unsafe-swiftshader --ignore-gpu-blocklist` (without the last two, Flutter paints nothing) and a 390 × 844 window.
  3. Connect to the page's DevTools WebSocket (Node has `WebSocket` built in). Use `Page.navigate`, `Input.dispatchMouseEvent` for clicks by coordinate, `Input.insertText` for typing, `Page.captureScreenshot`, and `Page.setInterceptFileChooserDialog` with `DOM.setFileInputFiles` for uploads.
  4. Wait about 10 seconds after a page load before the first click. Opening a route by URL (`/#/me/edit`) reloads the app and signs back in through the cookie, which saves hunting for buttons.
  5. The script used on 17 Nov 2026 lived in a temporary folder and is not in the repository.
- A quicker way to do the same without coordinates: evaluate `document.querySelector('flt-semantics-placeholder').click()` to switch Flutter's semantics on, then find a control by its label among the `flt-semantics` elements (`aria-label` or the text inside) and click the middle of its box. A text field has no label of its own: take the `input` nearest below the label's text. Run `Page.reload` to reload; `Page.navigate` to the address the page is already on does nothing.
- `context.go(...)` to the address a screen underneath already has does not rebuild that screen, and the `await context.push(...)` that opened the top screen never returns. The poster home therefore listens to the router and reloads whenever it comes back on top (`_routeChanged` in `poster_home_page.dart`); a new main tab that shows data other screens change needs the same.
- In a `Row`, a `Flexible` beside an `Expanded` takes half of the free width, even when its child is small: a chip wrapped in `Flexible` pushed a row's title onto three lines. Leave the chip unwrapped.
- A field's error text fades out, so a test that checks it is gone needs `pumpAndSettle()`, not one `pump()`.
- A photo that was part of a verification try cannot be sent again (`loadDocument` in `verification.service.ts` takes only documents with no case). A new try therefore needs both photos, even when only one failed.
- The generated Dart client leaves out fields that are null, so it cannot send JSON `null`. An API field the app must be able to clear accepts an empty string too (`about`, `businessName`).
- `PROFILE_ASSISTANT` defaults to `off` when it is missing from `api/.env`; the "Build my profile with AI" row then does not appear. Set it to `mock` to see the chat without a key.
- OpenStreetMap's search refuses a placeholder contact (an `example.com` address in `MAPS_CONTACT` gave 403). Use the project page or a real team email.
- A query parameter named `query` is generated as `query2` in the Dart client (the address search uses `search`).
- A NestJS DTO class used as a nested type must be declared above the class that uses it, or the API fails at start with "Cannot access … before initialization".
- A `ListTile` inside a coloured `Container` trips a Flutter assertion in tests; give it a `Material` parent.
- Widget tests draw text in a test font that is much wider than the app font, so a row that fits on a phone can overflow in a test. Let chips wrap (`Wrap`) and labels shrink (`Flexible`) rather than fixing the test.
- To see screens with the real fonts without running the API: in a throwaway test, load Fredoka and Plus Jakarta Sans and `MaterialIcons-Regular.otf` (from the Flutter SDK's `bin/cache/artifacts/material_fonts/`) with `FontLoader`, give the theme's text styles their own `fontFamily``, set `debugDisableShadows = false`, drive the app with the test helpers and save pictures with `matchesGoldenFile` and `flutter test --update-goldens`. Do not commit the test or the pictures.
- A test that builds a job "two days from now" must fix the time of day: the post-a-job form cannot take a shift that ends after midnight (J9), so such a test failed in the evening.
- `prisma migrate dev` waits for an answer it cannot show when it wants to reset the database, and holds a PostgreSQL advisory lock while it waits. Do not run it from a script or a tool without a terminal; apply a written migration with `pnpm prisma migrate deploy`. If it hangs, stop it and end its stale session (`pg_terminate_backend`).
- Prisma reads a PostgreSQL generated column as a column default. Declare it in the schema as `Unsupported(...)?` with `@default(dbgenerated("…"))`, or `prisma migrate diff` reports drift (`approx_location` in `jobs.prisma`).
- Cached address searches live 24 hours in Redis. When the shape of a `Place` changes, change the cache key (`maps:search:v2:`), or old entries come back without the new field.
- A `ValueNotifier` cannot be given to `RepositoryProvider.value`; provider refuses a `Listenable`. Hold plain state in a plain class.
- `Semantics(excludeSemantics: true)` also removes the tap action of the widgets below it. Give the `Semantics` its own `onTap`, or a screen reader cannot press the control (the filter button).
- In headless Chrome, the DOM `input` elements of a Flutter web form are not where the fields are drawn. Click the field where it appears on the screenshot, then `Input.insertText`. A fresh `--user-data-dir` avoids a cached build and an old session cookie.
- A widget test taps by position: a control below the 844 px fold needs `tester.ensureVisible` first.
- Fonts for the render recipe: download Fredoka and Plus Jakarta Sans from `github.com/google/fonts` (`ofl/`) into a temporary folder; the variable fonts work with `FontLoader`.
- A Dart field named `required` is generated as `required2`. Avoid that name in API DTOs (the verification item uses `isRequired`).

## 6. Review guide

Nobody but Claude has read this code yet: PRs #13 to #16 were merged without a review. A reviewer can still read them on `main` (or in the P1 pull request) and should look at these points in particular. They are known trade-offs or untested areas, not confirmed bugs.

### PR #14, verification

| # | Point | Where | What to decide or check |
| --- | --- | --- | --- |
| V1 | The eKYC and SSM adapters are mocks. Nothing reads a photo; every normal upload is approved | `api/src/modules/verification/providers/` | Replace with real adapters (Ai Wei Han, D-06). Until then nobody is really verified |
| V2 | Tables were drafted by Claude (decision D14). `verification_case_documents` (a student's card serves two cases) and `audit_logs` are not named in register §3 | `verification.prisma`, `platform.prisma` | Abdullah compares with his ERD |
| V3 | Foreign keys from M2's tables to `identity.users`. Code does not read across modules, but the Prisma relation exists | `identity.prisma` (two relation fields on `User`) | Keep the keys, or drop them for stricter module separation |
| V4 | Cases that wait for an Admin cannot be decided yet: unclear results, human reviews, and compliance cases with no office answer | `VerificationCasesService.decide()` is ready for it | Build with FR-24 |
| V5 | The timed work (retries, expiry, deleting ID images) runs on an in-process timer every 10 minutes with a Redis lock, not on BullMQ (ADR-06) | `verification-maintenance.service.ts` | Move onto BullMQ when the scheduler is built |
| V6 | The international office page asks "Is this student eligible to take part-time work?" The wording and the whole procedure are unconfirmed with any university | `compliance.service.ts`, `compliance_confirm_page.dart` | OI-12 |
| V7 | Anyone holding the office's link can answer it. The token is 256 random bits, single use, 14 days, and only its hash is stored | `compliance.service.ts` | Accept, or add a second step (for example a code sent to the office address) |
| V8 | A rejected international compliance case cannot be sent to the office again; only a human review remains | `verification.rules.ts` | Confirm this is intended |
| V9 | A user whose human review is also rejected has no way forward in the app | `verification.rules.ts` | Decide a support route. "Contact support" on screen 31 was left out because no support channel exists |
| V10 | No user is told when a case is decided later (by the university or an Admin); they see it when they open the app | — | Add with notifications (FR-21) |
| V11 | The app accepts JPEG and PNG only. The API also accepts a PDF for the SSM certificate, but the app's picker cannot choose one | `photo_picker.dart` | Add a file picker if PDF certificates matter |
| V12 | Encryption at rest is off for local MinIO | `S3_SERVER_SIDE_ENCRYPTION` in `api/.env.example` | Set to `AES256` where the app is hosted (NFR-06) |
| V13 | Not run on an Android or iOS device; the camera path is untested | `photo_picker.dart`, `ios/Runner/Info.plist` | Run on a phone or emulator |
| V14 | No general rate limit on the API yet (R6). The two compliance routes need no login | `verification.controller.ts` | Add a throttler before going public |
| V15 | `@nestjs/storage` is at version 0.0.5 | `api/package.json` | Watch for breaking changes when updating |

### PR #15, profile

| # | Point | Where | What to decide or check |
| --- | --- | --- | --- |
| F1 | The Claude adapter was never run against the real API (no key). The model name, the fallback setting and the structured answer are typed against SDK 1.8.0 but untested live | `claude-profile-assistant.ts` | With a key: set `PROFILE_ASSISTANT="claude"` and hold a chat. Check the answers, the cost per chat and what happens on a declined request |
| F2 | The AI chat conflicts with the client's "No advanced AI" as written in register §1 and ADR-10. The leader chose it (D7) knowing this; the register is unchanged | Register §1, ADR-10 | P15: get the client's and supervisor's answer, then update the register or switch the chat off (`PROFILE_ASSISTANT="off"` removes it from the app) |
| F3 | What the student types goes to Anthropic, outside Malaysia (OI-13). The chat says so before the first message and asks the student to leave out private details, but nothing stops them typing some | `profile_assistant_page.dart`, `profile-assistant.service.ts` | Decide the PDPA s.129 ground with OI-06; mention the processor in the privacy policy (P5) |
| F4 | The default model is `claude-opus-5-5`, at low effort. A smaller model would cost less per chat | `PROFILE_ASSISTANT_MODEL` in `api/.env` | Leader's choice once real chats can be measured |
| F5 | The model's answer is treated as a suggestion: only skills on the list pass, at most 10, and the "About me" is cut to 300 characters. Its wording is not otherwise checked | `profile-assistant.service.ts` | Accept; the student reads it before saving |
| F6 | The skills list (22 names) was written by Claude | `api/prisma/seed.ts` | The leader or the business analyst edits the list; re-seeding adds new names and never removes one |
| F7 | New tables `skills` and `student_skills`, and new columns, drafted by Claude (D14) | `identity.prisma` | Abdullah compares with his ERD |
| F8 | A poster who clears the business name becomes an individual poster and keeps any SSM approval, which then shows nowhere | `profile.service.ts` | Accept, or block clearing the name once SSM is approved |
| F9 | The phone number can be changed without any check | `profile.service.ts` | Accept until phone numbers are used for anything |
| F10 | The stat tiles show a dash for everyone, and five rows from screens 17 and 29 are missing, because the features behind them are not built | `me_page.dart` | Fill in with reviews (FR-18), applications (FR-10), jobs (FR-07) and the wallet (FR-17) |
| F11 | The nav shows two of the five destinations in the Figma design | `gc_bottom_nav.dart` | Add each destination with its feature |
| F12 | Profile photos are not shown to other users yet; only the owner sees their own | `profile.service.ts` | Needed for applicant and poster profiles (FR-09, FR-11) |
| F13 | FR-23 (account deletion and data export) is not built | — | Later; note that verification files and profile photos must go with the account |

### PR #16, post a job

| # | Point | Where | What to decide or check |
| --- | --- | --- | --- |
| J1 | The RM5 pay floor is not checked against the minimum wage (OI-14) | `jobs.constants.ts`, `job_money.dart` | P17 |
| J2 | Coordinates come from the app. The API only checks they fall in a rough box around Malaysia, which also takes in Singapore and Brunei | `maps-provider.ts` `isInMalaysia()` | Accept for the prototype, or have the API look the address up itself |
| J3 | "No edits after the first application" (D13) is not enforced, because applications do not exist | `jobs.service.ts` `canEdit()` | Wire to M4 with FR-10 |
| J4 | No PostGIS column yet: `jobs` holds plain latitude and longitude | `jobs.prisma` | Add the geography column and its index with the radius search (FR-08, ADR-04) |
| J5 | Job changes are not written to the outbox (JobPublished, JobCancelled) or the audit log | `jobs.service.ts` | Add with the outbox (ADR-07) |
| J6 | The job page says the job is posted, but students cannot see jobs until browsing is built | `poster_home_page.dart` | FR-08 |
| J7 | OpenStreetMap's public search is for light use: one request a second, no search-as-you-type, credit shown. The API caches and paces; heavy use needs a paid provider or a self-hosted copy | `places.service.ts`, `nominatim-maps.provider.ts` | Revisit before real traffic |
| J8 | `MAPS_CONTACT` is the repository address, which is private. OpenStreetMap accepted it | `api/.env.example` | Replace with a team email when one exists |
| J9 | A shift cannot run past midnight in the app (the end time is on the same date). The API allows it | `post_job_page.dart` | Add if night shifts matter |
| J10 | Paid hours and the times are entered separately, as in Figma. The hours start as the shift length | `post_job_page.dart` | Confirmed by the UI/UX designer on 18 Nov 2026 (UI/UX confirmations D2) |
| J11 | The poster home leaves out "Held", "Applicants" and the bell; the nav has Home, plus and Me | `poster_home_page.dart`, `gc_bottom_nav.dart` | Fill in with payments, applications and notifications |
| J12 | The job page was not in the Figma file | `job_page.dart` | Accepted as built on 18 Nov 2026 (UI/UX confirmations D1); frame "29b Job page" is drawn from it |
| J13 | Tables drafted by Claude (D14): `jobs`, and three address columns on `poster_profiles` | `jobs.prisma`, `identity.prisma` | Abdullah compares with his ERD |
| J14 | The 5-minute expiry timer is in-process, like verification's (V5) | `jobs-maintenance.service.ts` | Move onto BullMQ with the scheduler |

### Post a job, rebuilt to the new design (17 Nov 2026)

| # | Point | Where | What to decide or check |
| --- | --- | --- | --- |
| U1 | Clicked through in a browser against the API on 17 Nov 2026 (section 5). Four faults were fixed: going back to the home with `context.go` showed it as it was before (a draft missing after "Back to home", "Not verified" after verifying; this was in PR #14 and PR #16 too), so the home now reloads whenever it comes back on top; the figures card showed zeros when no job was open (UI-06), so it now waits for an open job; the job page said "hrs" where step 3 says "hours"; a field under the mouse turned grey | `post_job_page.dart`, `poster_home_page.dart`, `job_page.dart`, `gc_text_field.dart` | Read the four changes |
| U2 | Not run on a phone, with the keyboard open, on a small screen or with large text. The fixed button moves up with the keyboard, which leaves little room on a short screen | `gc_task_scaffold.dart` | Try on a phone or an emulator |
| U3 | The main button is disabled while a required field is empty and checks the values when pressed. An empty step therefore shows no error text, only a disabled button | `post_job_page.dart` `_filled()` | Confirm with the UI/UX designer; rule UI-02 says the same |
| U4 | The character count sits under the text box, where Flutter draws it, not inside the box as in the reference | `gc_text_field.dart` | Accept, or draw a custom counter |
| U5 | The date and time pickers and the confirm dialogs are Flutter's own, unstyled | `post_job_page.dart`, `job_page.dart` | Style with the rest of the dialogs |
| U6 | The "Open" filter also lists filled and in-progress jobs; "Closed" lists completed, cancelled, expired and suspended ones (D7). A filter stays selected when its list becomes empty | `poster_home_page.dart` | Accept |
| U7 | A draft is edited from a pencil in the bar, because its main button is "Post job". The reference shows a "more" button there, which was not built | `job_page.dart` | Accept, or draw the menu |
| U8 | The greeting has no business name under it as in the reference: the signed-in user's data has no business name | `poster_home_page.dart` | Add when the home loads the profile |
| U9 | "Your job is posted." has no second line. The reference says "Verified students can apply now", which is not true until browsing exists (J6) | `poster_home_page.dart` | Add the line with FR-08 |
| U11 | After an address search in the web build, the typed text is left selected (highlighted). It does no harm and was not looked into | `place_search_field.dart` | Fix if it shows on a phone |
| U10 | The shared `PlaceSearchField`, `GcTextField`, `GcButton`, `GcChip` and `GcStatusChip` changed, and the edit-profile address field changed with them. Other screens were covered by the existing tests only | `app/lib/core/widgets/` | Look at edit profile, verification and the Me tab once |

### Verification, rebuilt to the new design (18 Nov 2026)

| # | What to check | Where | What to do |
| --- | --- | --- | --- |
| W1 | The retry button says "Retake photos", not "Retake selfie" as the leader approved (D12): the API needs both photos again for a new try | `verification_result_view.dart`, `verification.service.ts` `loadDocument` | Accept, or let the API reuse the photo that passed |
| W2 | The office's page says "The link stops working on" with the real date, not "after 14 days" as approved (D10): the office may open the email days after it was sent | `compliance_confirm_page.dart` | Accept |
| W3 | A card of tips for a better ID photo was added beside the approved selfie tips. Claude wrote the three tips | `verification_result_view.dart` `_Tips` | The UI/UX designer edits the wording |
| W4 | The status screen says "your university's international office", without the university's name as in the reference: that screen does not load the profile | `compliance_status_page.dart` | Add when the summary carries the name |
| W5 | The SSM screen has no reference screen; it was built from the rules | `ssm_page.dart` | Abdullah adds a frame or accepts it |
| W6 | The form no longer shows "Agree to the selfie check to continue": the button is disabled until both photos are added and the box is ticked (UI-02) | `verification_page.dart` | Accept |
| W7 | "In review" for a local student or a poster has no reference screen. It uses the layout of "You're verified" with waiting chips | `verification_page.dart` `_done` | Accept |
| W8 | Step titles on the status screen wrap to two lines beside their chips | `compliance_status_page.dart` | Accept, or shorten the titles |
| W9 | Not run on a phone: the camera, the photo library and the bottom sheet that offers them ran only in tests (V13) | `choose_photo.dart` | Try on a phone or an emulator |

### Carried over from PR #13 (merged without these being settled)

| # | Point | Where | What to decide or check |
| --- | --- | --- | --- |
| R1 | Done on 17 Nov 2026 in headless Chrome: the cookie is HttpOnly, SameSite=Strict, path `/v1/auth`, and a reload stays signed in. Not yet clicked through by a person | `auth.controller.ts`, `auth_repository.dart` | Optional: repeat by hand |
| R2 | The refresh cookie is SameSite=Strict. Hosting the web app and the API on different registrable domains would break staying signed in | `auth.controller.ts` `respond()` | Keep both under one registrable domain when hosting is chosen |
| R3 | The login lock is per email, so anyone who knows a user's email can lock that user out for 15 minutes | `login-lock.service.ts` | Accept (leader decision D4) or add a per-IP limit later |
| R4 | Posters' emails are not confirmed; only students get a code | `auth.service.ts` `needsEmailVerification()` | Confirm this is intended |
| R5 | Sign-up returns `EMAIL_TAKEN`, which shows that an account exists | `auth.service.ts` `createUser()` | Usual trade-off; accept or change |
| R6 | No general rate limit on the API yet | `api/src/` | Add a throttler before going public |
| R7 | If an email fails to send, the error is logged and the user can ask again | `auth.service.ts` `sendCode()` | Accept or change |
| R9 | Identity tables were drafted by Claude (decision D1), not from the ERD | `identity.prisma` | Abdullah compares with his ERD |
| R10 | `device_tokens` (register §3, M1) is not created yet | `identity.prisma` | Add with push notifications (FR-21) |
| R11 | No admin accounts, super admin seed or admin second factor yet | `identity.prisma` | Build with FR-24 |
| R12 | Emails go straight through the `Mailer` port, not through the outbox (ADR-07), because the outbox relay does not exist yet. The international office's email does the same | `auth.service.ts`, `compliance.service.ts` | Move to the outbox when it is built |

## 7. Pending

### Waiting on people

| # | Item | Owner | Source |
| --- | --- | --- | --- |
| P1 | Done on 17 Nov 2026 (PR #17). Still to do: delete the merged branches. On 20 Nov 2026 GitHub held 29 of them, with `feat/verification`, `feat/profile` and `feat/post-a-job` among them | Abdullah (merges, per README); leader decides | Section 3 |
| P2 | Review the identity, verification, profile and jobs tables against the ERD | Abdullah | Sign-up minutes A1; verification minutes A1 |
| P3 | Check each of the 14 university email domains in `api/prisma/seed.ts`, fix and re-seed | TBC | Sign-up minutes A2, OI-10 |
| P4 | Done on 18 Nov 2026: the built "Confirm your email" and "Reset your password" screens are accepted, and frames 03b, 30c and 30d are drawn from them | Abdullah | Sign-up minutes A3; UI/UX confirmations D1 |
| P5 | Terms and privacy policy pages; the sign-up checkbox has no links until they exist | TBC | Sign-up minutes A4 |
| P6 | Who pays the payment gateway's processing fee (poll in the group chat) | Mazihang (business analyst) | Pending-decisions minutes A5, D-01 |
| P7 | The real app ID. `com.gigconnect.gigconnect` is a placeholder in `app/android/app/build.gradle.kts` and `app/ios/Runner.xcodeproj/project.pbxproj` | Group leader | Phase 1 |
| P8 | Capstone 2 deadline, so the plan and Appendix A can carry dates | Group leader | Pending-decisions minutes, next meeting |
| P9 | Done on 18 Nov 2026 (PR #22): the reversed lockup is in `branding/logo/`. Still to do: use it on the welcome screen, when sign-up and log in are rebuilt | Group leader (the app) | Phase 1 |
| P10 | Done on 18 Nov 2026 (PR #27): a ruleset is active on `main`. The README records its status and bypass list, not which rules it turns on | Abdullah | README "Enforcement" |
| P11 | GitHub usernames for Ai Wei Han, Mazihang and Justin Valentino | Each member | README "Team and roles" |
| P12 | Open verification items OI-01 to OI-14 (updated 3 Dec 2026: OI-10 to OI-14 added. OI-10 to OI-14 are not yet checked) (SSM API, PDPA retention and biometric consent, BNM e-money, AWS services in ap-southeast-5, cross-border transfers, NIST source, log-sheet rules) | Abdullah; OI-09 TBC | `docs/open-items.md` |
| P13 | Choose the real eKYC provider and its confidence threshold; replace the mock adapter | Ai Wei Han | Verification minutes A2 |
| P14 | Find each university's international-office email and confirm the office will answer a one-time link (OI-12) | TBC | Verification minutes A3 |
| P15 | Tell the client and the supervisor about the AI profile chat and get it accepted against "No advanced AI"; update register §1 and ADR-10 | Group leader | Verification minutes A4, D7 |
| P16 | Create an Anthropic API key, set `PROFILE_ASSISTANT="claude"` and `ANTHROPIC_API_KEY` in `api/.env`, and try the AI profile chat for real (F1) | Group leader | Verification minutes A5 |
| P17 | Check the legal minimum wage for part-time student work, so the RM5 pay floor can be confirmed (OI-14) | TBC | Verification minutes A6, D13 |
| P20 | A team email for `MAPS_CONTACT` (J8), and a support address for "Contact support" (V9) | Group leader | PR #16 |
| P18 | Done on 18 Nov 2026 (PR #23): BR-02 and FR-04 say SSM is optional and only adds the badge | Abdullah (register owner) | Verification minutes A7, D3 |
| P19 | Check the SSM number format (OI-11) | TBC | `docs/open-items.md` |
| P21 | Partly done on 18 Nov 2026: the component kit has the redesign additions, and 19 frames are redrawn on the page "Screens: v2 redesign". The other frames on the student and poster pages still have the old layout | Abdullah (UI/UX) | UI redesign minutes A1; `design/figma-links.md` |
| P22 | Done on 10 Dec 2026: confirmed as proposed. Abdullah builds the dashboard screens, now in `admin/` (ADR-17); the leader builds admin sign-in, the authenticator code, the role check and the super admin seed | Group leader | Web-build minutes D2, A1; minutes 2026-12-10, D2 |
| P23 | Confirm, change or refuse the wider admin scope and its "designed only" marking. After the answer, Abdullah updates `docs/admin-scope.md` and FR-24 | Group leader, then Abdullah | Admin-scope-extension minutes D1, D2, A1, A4 |
| P24 | Bring diagram 04 up to the admin scope, and check its PNG (updated 3 Dec 2026: the PNGs of diagrams 01 to 04 were re-exported in PR #50, and diagram 04's admin extension was merged in PR #42. Check the diagram 04 PNG against the admin scope before closing this row.) The amber parts stay marked "(proposed)" until P23 is answered | Abdullah | PRs #38 to #40, "Still unverified" |
| P25 | Done on 10 Dec 2026: the five open points for browsing jobs are decided (browse-jobs minutes D5 to D9) | Group leader | Browse-jobs minutes A2 |
| P26 | Change the register glossary (§4) so student screens say "job", not "gig" | Abdullah (register owner) | Browse-jobs minutes D7, A4 |
| P27 | Seven built strings still say "gig" on student screens: the welcome tagline "Gigs that fit your week.", two lines on the account-type screen, "You can apply for gigs." (verification and compliance status), "You can browse gigs but cannot apply yet." and the "Gigs" stat on the Me tab. D7 says "job"; the tagline is also a brand line. Decide whether all seven change | Group leader | Browse-jobs minutes D7; PR #77 |
| P28 | Confirm the new wording in PR #77 (the list under "New wording for the leader to confirm"), including the iOS location prompt | Group leader | PR #77 |
| P29 | Branch `docs/admin-app-decisions-10-dec` (another session's) carries an accidental commit `9a98b3b` of the browse session; reset it to `d5e7d38` (`git reset --keep d5e7d38`). Its own commit `d5e7d38` adds `docs/minutes/2026-12-10-browse-jobs-open-points.md`, which repeats D5 to D9 already merged in PR #75 | Owner of that session / group leader | Section 3, browse session note 6 |
| P30 | Run browse on a real Android phone and iPhone: the location prompt, coarse location on Android, the iOS prompt text, and location switched off (V13) | Group leader | PR #77 "Still unverified" |

### Build work not started

In register order. Build SHORT_TERM jobs end to end first; FR-22 (monthly long-term jobs) comes after the core loop works (decision D-02).

| Next | Requirements | Module | Notes |
| --- | --- | --- | --- |
| Browse jobs, the map | FR-08 | M3 | List, filters and detail are in PR #77. The map screen (screen 07) with `flutter_map` and OpenStreetMap tiles is the next pull request (D4); read the tile usage policy and show its credit first (A3). It plots `approxLatitude` and `approxLongitude` only (D2, D13). "Top matches" waits for Ai Wei Han's rule (D5) |
| Apply and accept | FR-10 to FR-13 | M4, M6 | Accept takes a row lock in raw SQL (BR-04); 15-minute spot hold (BR-03) |
| Check-in and completion | FR-14 to FR-16 | M5, M6 | QR token plus 200 m check (BR-13); auto-release after 48 h (BR-06) |
| Payments and wallet | FR-12, FR-16, FR-17 | M6 | Gateway not chosen; double-entry ledger (NFR-03); depends on P6 |
| Reviews, reports, trust rules | FR-18 to FR-20 | M7, M8 | |
| Notifications | FR-21 | M9 | Firebase Cloud Messaging push, email, in-app inbox |
| Admin | FR-24 | via owning modules | `docs/admin-scope.md`; the verification queue is waiting for it (V4); super admin seeded first; second factor required; release all or refund all only. Who builds which part is decided (minutes 2026-12-10, D2); how much of the Figma admin is in scope is not (P23). Started: the shell and review queue (#51) are on `main` with sample data and move to `admin/` next (minutes 2026-12-10, A1). The register and ADR-13 updates (A2) and admin sign-in in the admin app (A3) are open |
| Long-term jobs | FR-22 | M4, M6 | After the core loop |

## 8. Future work

### First, with people

1. **Done:** the pull request from `feat/post-a-job` into `main` is merged (PR #17), so `main` holds everything built. Abdullah can still review #13 to #16 after the fact; section 6 lists what to look at in each.
2. **The leader:** answer the wider admin scope (P23; P22 was answered on 10 Dec 2026), so diagram 04 can go ahead; build admin sign-in for the new admin app (minutes 2026-12-10, A3); tell the client and the supervisor about the AI profile chat (P15); create the Anthropic key and try the chat for real (P16); choose a team email (P20). If the client says no to the chat, set `PROFILE_ASSISTANT="off"`: the "Build my profile with AI" row disappears from the profile, the API refuses the chat, and the rest of the profile works as before.
3. **Abdullah:** compare the new tables with the ERD (P2); update register §1 and ADR-10 for the AI profile chat once the client has answered (P15); re-export the diagram PNGs and update diagram 04 (P24). BR-02 is done (P18).
4. **Ai Wei Han:** choose the real eKYC provider and replace the mock (P13).

### Rebuilding the built screens to the new design

Post a job and verification are done. The rest still use `GcHeaderScaffold` (the mint band on every screen). The leader set the order on 17 Nov 2026 (UI redesign minutes D8): verification, then the profile and the AI chat (next), then sign-up and log in. For each flow:

1. Open its reference screens in `design/ui-reference/` and read the minutes' "Open questions carried forward". Put every change of wording or behaviour to the leader before building it.
2. Build with the shared widgets: `GcTaskScaffold` for a screen with a back or close button, `GcTabScaffold` for Home and Me, and the others listed in section 4.
3. Render the screens with the real fonts and look at them next to the reference (the recipe is under "Traps already hit").

When the last screen has moved over, delete `GcHeaderScaffold`.

### Next feature: browsing jobs (FR-08, FR-09)

Built on 10 Dec 2026 in PR #77 (draft), apart from the map. Next: the map pull request (D4, A3), then "Apply and accept" (FR-10 to FR-13). The record below is kept for reference.

It is next in register order, and it is what makes a posted job visible to students. The leader decided four points on 20 Nov 2026 (`docs/minutes/2026-11-20-browse-jobs.md`):

| # | Decision |
| --- | --- |
| D1 | Any signed-in student can see the list and a job's detail; applying stays locked until verified. Signed-out visitors see no jobs |
| D2 | Before acceptance a student sees the area, the distance and an approximate map point, never the exact coordinates or address. `jobs` gets an area column |
| D3 | The student's position comes from the phone's location (`geolocator`), with the address search as the fallback |
| D4 | The first pull request is the API search, list, filters and job detail; the map (`flutter_map`, OpenStreetMap tiles) comes in the next one |

Decided on 10 Dec 2026 (D5 to D19; D13 to D19 cover the approximate point, the poster line, the search box, the filter values, the job detail, the safety banner and the home screen): sort by distance then start time with no "Top matches" label, in one replaceable function (D5); "SSM verified only" instead of "Verified posters only" (D6); "job" on every screen (D7); OPEN jobs only, until their start time (D8); a date filter with "Any day", "Today", "This week" and "Pick a date" (D9); the screens wait for PRs #70 and #73 (D10); layout from the Figma exports 06, 07, 08 and 32 and references `s20` and `s16`, look from the Direction A Figma file (D11).

Technical work that comes with it: add the PostGIS geography column and its index to `jobs` (J4), and write the radius search in raw SQL (ADR-15). NFR-01 asks for a radius search over 10,000 jobs in 500 ms at p95.

### After that, in register order

The table in section 7 ("Build work not started") lists every remaining feature. Short-term jobs go end to end first; long-term jobs (FR-22) come last (D-02).

### Platform work that several features are waiting for

| Work | Waiting for it |
| --- | --- |
| Outbox and its relay (ADR-07) | Emails (R12), job and verification events (J5, V10), notifications (FR-21) |
| BullMQ scheduler (ADR-06) | The two in-process timers (V5, J14), and later the 15-minute spot hold, 48-hour auto-release and no-show timers (BR-03, BR-06, BR-07) |
| A general rate limit (throttler) | Going public (R6, V14) |
| Admin screens, super admin seed and second factor (FR-24) | Every verification case that waits for an Admin (V4), disputes, suspensions |
| Payment gateway choice and the ledger (ADR-05, NFR-03) | Accepting an applicant (FR-12), the wallet (FR-17); also needs P6 |
| Module boundary lint rule and coverage target (NFR-11) | Nothing blocks on it, but it is promised in the register |
| A run on Android and iOS | The camera, photo library and secure storage have only run in tests and in Chrome (V13) |

### Starting the next session

Read this file first, then the minutes named in section 1. Run `git fetch` and `gh pr list --state all` before anything else: pull requests from other members land between sessions, and this file missed 19 of them once. Start the next branch from `main`. Do not stack branches again unless each pull request is retargeted to `main` before it is merged. Copy any new lines from `api/.env.example` into `api/.env`, and run `docker compose up -d`, `pnpm db:migrate` and `pnpm db:seed` in `api/`.
