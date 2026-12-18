# GigConnect

Capstone project, Taylor's University, PRJ63504 (group of five). A marketplace where university students in Malaysia take short-term and semester-long jobs, with payment held until the work is approved.

## Scope

Source: `architecture/00-decision-register.md` §1 (v1.2, 16 Nov 2026).

1. Job seekers: university students in Malaysia only, local and international. Fresh graduates and freelancers are out of scope.
2. Job posters: individuals and businesses (a business can add an optional SSM registration check).
3. Job types: short-term (one day, e.g. event crew) and long-term (one semester, about 4 months).
4. Payment: the poster pays when accepting a worker, a licensed payment gateway holds the funds, and they are released to the student on approved completion.
5. Admin: a light admin role reviews what automation and rules cannot decide (ADR-14, `docs/admin-scope.md`).
6. Out of scope: chat, ML matching, timetable clash detection, back-office features beyond the light admin, and real money in the prototype.

## Team and roles

| Member | GitHub | Role |
| --- | --- | --- |
| Ahmad Ali A Algarni | `@rnl180` | Group leader; project manager; mobile and web |
| Abdullah Alata | `@alata-9` | System architect; UI/UX; web developer; application security and safety |
| Ai Wei Han | TBC | AI engineer |
| Mazihang | TBC | Business analyst; test lead |
| Justin Valentino | TBC | Backend developer |

GitHub usernames are added only when the member gives them; "TBC" means not yet provided. Source: Abdullah's briefs, 15 Nov 2026 (roles) and 16 Nov 2026 (username, web developer). "Backend developer and design" for Abdullah is Abdullah's own addition (wording set by Abdullah on 16 Nov 2026); the group has not agreed it. **Not yet checked against the project documents.** Confirm each row before relying on it. Checked against this repository:

- Consistent: the register names Abdullah as owner of system architecture, and `architecture/README.md` assigns UI/UX wireframes and HCI evaluation to Abdullah.
- Web developers: Abdullah Alata and one other member, name TBC (Abdullah's brief, 16 Nov 2026).
- Resolved 18 Nov 2026: the mobile app and the website are one Flutter codebase, built together by the group leader, and Abdullah does not take over a web build ([minutes](docs/minutes/2026-11-18-web-build-and-admin-split.md), D1). On 10 Dec 2026 the group leader confirmed who builds the admin (same minutes, D2) and accepted ADR-17: the admin dashboard is a separate Flutter app in `admin/` ([minutes](docs/minutes/2026-12-10-admin-app-and-pr-queue.md)).
- Backend developers: Abdullah Alata designs the backend and Justin Valentino implements it (Abdullah, 16 Nov 2026). The group has not agreed this split.
- Role-scope conflict: the register excludes ML matching ("No advanced AI", ADR-10), so the AI engineer role has no feature in scope. See D-06 in `docs/decisions-pending.md` (closed Yes on 16 Nov 2026: Ai Wei Han owns rule-based matching, the reliability score and the eKYC integration).
- Role-scope conflict: the sharing rule reserves backend, database and API design for Abdullah's Chapters 3–4, while Justin's role is backend developer. The proposed design/implementation split (above) would keep backend design in Abdullah's chapters only, but it is not agreed. See D-05 in `docs/decisions-pending.md` (closed Yes on 16 Nov 2026).
- Role-scope conflict: the sharing rule reserves test design and traceability for Abdullah's Chapters 3–4, while Mazihang's role is test lead. See D-07 in `docs/decisions-pending.md` (closed Yes on 16 Nov 2026).

## Repository map

| Path | Contents | Owner |
| --- | --- | --- |
| `architecture/00-decision-register.md` | Master list of scope, actors, modules, glossary, business rules, FR/NFR and ADR summaries. Every other file uses its names | Abdullah |
| `architecture/01`–`04-*.drawio` | Use case, DFD, system flow (activity) and C4 L1/L2 diagrams: the four diagram types the module lets the group share | Abdullah |
| `architecture/png/` | One PNG per diagram page, for reports | Abdullah |
| `architecture/adr/` | One file per architecture decision; index in `ADR-000-index.md` | Abdullah |
| `branding/` | Logo SVG masters, design tokens (JSON) and guidelines for Direction A "Soft Signal" (approved 4 Dec 2026). Direction G "Mint Ink" is retired | Abdullah |
| `design/` | Figma link in `design/figma-links.md`; final screen exports (PNG, 390 × 844) in `design/exports/`; student-side and poster-side flows in `design/flows/` | Abdullah |
| `docs/appendix-a-responsibility-map.md` | Milestones, features and responsibility map (owners TBC) | Group |
| `docs/decisions-pending.md` | Assumptions the group must confirm, with status | Group |
| `docs/admin-scope.md` | What the light admin can and cannot do (ADR-14) | Group |
| `docs/open-items.md` | Claims flagged [VERIFY] / [VERIFY-MY], with the primary source checked | Group |
| `docs/log-sheets/` | Signed weekly supervision log sheets | Group |
| `docs/minutes/` | Meeting minutes (template inside) | Group |
| `.github/` | CODEOWNERS, the pull request template and the CI workflow | Abdullah (CI workflow: Ahmad and Abdullah) |
| `api/` | NestJS API and worker (ADR-01, ADR-03, ADR-15) | Ahmad (`@rnl180`) |
| `app/` | Flutter app for iOS, Android and web (ADR-13, ADR-15) | Ahmad (`@rnl180`) |
| `docker-compose.yml` | Local PostgreSQL + PostGIS, Redis, Mailpit and the private file bucket (MinIO) | Ahmad (`@rnl180`) |

Abdullah's individual Chapter 3/4 material (architecture files 05–14) is deliberately not in this repository, because of the module's sharing rule (register §12). Do not copy it into this repository or into your report.

## Development setup (Windows and macOS)

Install once:

1. **Git.** On Windows, keep the default "Checkout as-is, commit as-is"; the repository's `.gitattributes` fixes line endings.
2. **Docker Desktop.** On Windows, turn on WSL 2 when the installer asks.
3. **Node.js 22 or later** (`.nvmrc`), then run `corepack enable` once so `pnpm` matches the version in `api/package.json`.
4. **Flutter 3.47.2** (the version CI uses).

Run the project:

```sh
docker compose up -d                 # PostgreSQL + PostGIS on port 5433, Redis on 6380, Mailpit (inbox at http://localhost:8025), file bucket on 9002 (console at http://localhost:9003)

cd api
cp .env.example .env                 # Windows PowerShell: Copy-Item .env.example .env
pnpm install
pnpm db:migrate                      # create the tables (first time and after each new migration)
pnpm db:seed                         # universities for the sign-up drop-down
pnpm start:dev                       # http://localhost:3000/health, API docs at http://localhost:3000/docs

cd ../app
flutter pub get
flutter run -d chrome --web-port 8080   # or pick an emulator or phone
# Android emulator: add --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Checks that CI runs on every pull request:

```sh
cd api && pnpm lint && pnpm typecheck && pnpm test && pnpm build && pnpm test:e2e
cd app && dart run tool/gen_tokens.dart --check && dart run swagger_parser --check && flutter analyze && flutter test
```

Emails in development (sign-up codes, password resets, the international office's link) land in Mailpit: http://localhost:8025.

Uploaded files in development (ID photos, selfies, SSM certificates) go to the MinIO bucket `gigconnect-private`. Its console is at http://localhost:9003 (user `gigconnect`, password `gigconnect-dev-secret`). When `api/.env.example` gains new settings, copy them into your `api/.env`.

The address search is set by `MAPS_PROVIDER` in `api/.env`: `openstreetmap` (free, no key; needs internet) or `mock` (no network; what CI uses).

The AI profile chat is set by `PROFILE_ASSISTANT` in `api/.env`: `mock` (canned answers, no model, the development default), `claude` (needs `ANTHROPIC_API_KEY`; never commit a real key) or `off`.

After changing an API route or DTO: run `pnpm openapi` in `api/` (updates `api/openapi.json`), then `dart run swagger_parser` in `app/` (updates the Dart client in `lib/api/generated/`). Commit both; CI fails if either is stale.

Brand values live in `branding/tokens.json`. After changing it, run `dart run tool/gen_tokens.dart` in `app/` and commit the generated `lib/core/theme/tokens.g.dart`.

## Opening the diagrams

GitHub does not render `.drawio` files. Either:

- view the PNG of each page in `architecture/png/`, or
- open the file in diagrams.net (draw.io): download the `.drawio` file and use File → Open, or use draw.io's "Open from GitHub". Each file has one diagram per page tab.

Edit diagrams only in draw.io, then re-export the PNGs in the same pull request.

## Branch and pull request rules

1. No direct pushes to `main`. Every change goes through a pull request, and Abdullah merges.
2. One pull request per concern (for example one task, one log sheet, one diagram change).
3. Branch names: `<type>/<short-topic>`, e.g. `docs/minutes-2026-11-20`, `feat/branding`.
4. Commit messages follow Conventional Commits: `<type>(<optional scope>): <summary>`, with type one of `feat`, `fix`, `docs`, `chore`, `refactor`, `test`. Example: `docs(log-sheets): add log sheet 03`.
5. Use the pull request template: what changed, what was verified, what is still unverified.

Enforcement: a ruleset named "Abdullah" is active on `main`, with an empty bypass list, so it applies to every account including the owner (Settings, Rules, Rulesets; screenshot from Abdullah, 18 Nov 2026). The screenshot shows the status, the target branch and the bypass list, not the rules the ruleset turns on. A rule above that the ruleset does not turn on still holds by agreement only. Code owners: on a personal private repository they need GitHub Pro or a paid organisation plan (GitHub Docs, "About code owners", opened 15 Nov 2026); Abdullah reports GitHub Pro (16 Nov 2026).

## Status

Phase 1 has started: the API and app skeletons, local services and CI are in place. Stack: modular monolith, NestJS API, PostgreSQL + PostGIS (ADR-01, ADR-03, ADR-04), one Flutter codebase for iOS, Android and web (ADR-13), and the development stack in ADR-15. The pending decisions were closed on 16 Nov 2026 (`docs/minutes/2026-11-16-pending-decisions.md`).

## Known risks

| Risk | Detail | Status | Owner |
| --- | --- | --- | --- |
| Name overlap | Informal check by Abdullah (16 Nov 2026): no company or app found using GigConnect as its primary name. | Informal check only | Group |
| Unenforced repository rules | See "Enforcement" above: branch rules were not technically enforced until a ruleset was enabled on `main` | Closed, 18 Nov 2026: ruleset "Abdullah" active on `main`, bypass list empty (screenshot from Abdullah) | Abdullah |
