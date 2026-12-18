# ADR-17: A separate admin app and entrance

- Status: Accepted, 10 Dec 2026, by both decision makers ([minutes 2026-12-10](../../docs/minutes/2026-12-10-admin-app-and-pr-queue.md), D1). It amends [ADR-13](ADR-13-flutter-single-client.md) and [ADR-14](ADR-14-light-admin-role.md) as set out in Consequences; those files change in a later pull request.
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.
- Scope: where the admin screens are built, served and signed in to. It does not change what an Admin may do ([docs/admin-scope.md](../../docs/admin-scope.md)) or who builds which part, except where it says so.
- History: first proposed on 25 Nov 2026 as a second entry point of the same Flutter app (now option 2 below). Changed on 26 Nov 2026 to a separate admin app in this repository, Abdullah's choice. The group leader agreed on 10 Dec 2026.

## Context

- ADR-13: one Flutter codebase for iOS, Android and web; "the admin screens are part of the web build, behind the admin role". It rejected "a separate web app" because of the cost of a second codebase.
- ADR-14: the light admin is a role, not a module. An Admin can move frozen money and suspend users, so Admin accounts are high-value targets (ADR-14, Limitation).
- `docs/admin-scope.md`: admin and super admin sign-in needs an authenticator code; no admin account is created from the app's sign-up screens; admin endpoints check the admin role on the server for every request (rule 6, NFR-05).
- As built in the first admin piece (pull request #51), the admin screens are routes in the public app (`app/lib/features/admin/`). An Admin signs in on the public log-in screen and is then redirected to `/admin/queue`; any other role is redirected away. Flutter web compiles every route into one JavaScript bundle, so the admin screens ship to every visitor (derived from how Flutter web builds; verify against the Flutter documentation).
- The redirect only hides screens. It is not an access control: the control is the server's role check (rule 6), which is the group leader's part (minutes 2026-11-18-web-build-and-admin-split, D2, confirmed on 10 Dec 2026).
- Both apps can share the two contracts that already have a single source: the API, described by `api/openapi.json` and turned into a Dart client by `swagger_parser`, and the brand, described by `branding/tokens.json` and turned into Dart by `app/tool/gen_tokens.dart`. CI already checks that both generated files match their source (`.github/workflows/ci.yml`).
- The API allows browser requests only from the origins listed in `CORS_ORIGINS` (`api/src/main.ts`). A second origin is a configuration value, not a code change.
- Keeping administrative interfaces apart from the public application and restricting who can reach them is established consensus in web security practice, verify source. The OWASP Web Security Testing Guide has a test for finding administrative interfaces; its page could not be opened, so it is not cited.

## Decision

Accepted:

1. The admin dashboard is its own Flutter web app in this repository, in a top-level `admin/` folder next to `app/`, with its own `pubspec.yaml`, entry point, router, state, widgets, tests and CI job. It is built and deployed on its own address (for example an `admin` host name). No Dart source is shared between `admin/` and `app/`: the public app cannot import admin code, and the admin app carries none of the public app's packages.
2. The two apps share contracts, not code. Each generates its own API client from `api/openapi.json` and its own token file from `branding/tokens.json`, and CI checks both in each app. Both use the same Flutter version and the same stack (Bloc and GoRouter, ADR-15), so a team member can work in either.
3. Admin and super admin sign-in exists only in the admin app. The public log-in refuses an account whose role is ADMIN or SUPER_ADMIN, and says where to sign in. The authenticator code (admin scope) belongs to the admin app.
4. The admin address, and the admin API paths, are reachable only from an allowlist of networks, as a production requirement. How is each member's deployment design and is not recorded in this repository (register §12).
5. The server role check on every admin request (rule 6, NFR-05) stays the control. Nothing in this decision replaces it: a separate app is not a security control on its own.
6. An admin account is only an admin account. Today `users.account_type` is required, so an Admin is also a student or a poster and can use the marketplace with the same sign-in (`identity.prisma`). An admin account has no student or poster profile and cannot apply, post or be booked; a team member who also wants to use the marketplace has a second, ordinary account. This also keeps rule 4 ("an Admin cannot act on a case that involves their own account") simple.
7. Admin sessions are short and re-checked. An admin session lasts hours, not the 30 days of the public app (`REFRESH_TOKEN_TTL_SECONDS`); releasing or refunding a frozen Payment and adding or removing an Admin ask for the authenticator code again. The exact lengths are for the group leader's admin sign-in work [TBC].
8. Admin sign-ins are audited. Every admin sign-in, failed sign-in and authenticator failure is written to `audit_logs`, so the audit log shows who could act, not only what was done (NFR-12).

What stays the same:

- One repository, one API, one database. The API serves both apps; the admin endpoints are the same whichever app calls them.
- Flutter for both, so ADR-13's choice of Flutter still holds; only its "admin screens are part of the web build" line changes.
- ADR-14: the admin is a role, not a module.

## Alternatives

| | Option 1: separate admin app in this repository (chosen) | Option 2: second entry point of the public app | Option 3: as ADR-13 and ADR-14 (same build, role gate) | Option 4: separate repository |
| --- | --- | --- | --- | --- |
| Admin code in the public bundle | No, and the public app cannot import it | No, as long as no public file imports admin code | Yes | No |
| Public packages in the admin build | None | Same package set as the public app | Same | None |
| Admin log-in on the public screen | No | No | Yes | No |
| Can the entrance be restricted to a network | Yes | Yes | No: it shares the public address | Yes |
| API client and brand tokens | Generated in each app from the one source | Shared | Shared | Copied by hand into the other repository, or synced by a script |
| Shared widgets | Written again for the admin (desktop layout, its own set) | Shared | Shared | Written again |
| Files the two builders both touch | None in the Flutter code | The router and the dependencies file | The router and the dependencies file | None |
| Releases | Independent | Together | Together | Independent |
| Cost | A second Flutter project, CI job and deployment; widgets kept in step by hand | A second entry file, route table and deployment | None | Option 1, plus a second repository, CI setup and access list, and the decision records in two places |

Why option 1 over option 2: the separation is enforced by the folder boundary rather than by everyone remembering not to import admin code; the admin build carries none of the public app's packages (for example the photo picker), so a fault in one of them does not reach the admin; admin work no longer touches the files the group leader edits in `app/`, which was already the reason for keeping admin code in its own folder (minutes 2026-11-18, A2); and the two apps can be released on their own. Why not option 4: the API contract, the brand tokens, this record and CI would each exist twice, for no further separation of what ships.

## Consequences

- ADR-13 is amended: the admin screens are not part of the public web build. Register §1 (Clients), §9 (ADR-13 and ADR-14 rows), `docs/admin-scope.md` ("The Admin works in the web build of the Flutter app"), the repository `README.md` and the C4 L2 diagram (an "Admin web app" container next to the public app) change in the same later pull request.
- The admin code on pull request #51 moves from `app/lib/features/admin/` to `admin/`, with the widgets it added (`GcTableCard`, `GcEmptyCard`, the check option on `GcChip`) re-homed in the admin app. The case page brief (next piece) targets `admin/`.
- CI gains an "Admin (Flutter)" job with the same checks as the app job: tokens, API client, format, analyze, test. `.github/CODEOWNERS` gains `/admin/`.
- Design drift is the main running cost: the admin app's widgets are written to the same tokens but are not the public app's widgets, so a change to a shared look is made twice. The admin is desktop-only (Figma "Screens: admin", 1440 wide), so most of its widgets differ from the mobile-first public ones anyway (derived).
- The refresh token on web is kept in an httpOnly cookie (ADR-13, Limitation). The admin app is a different origin, so it has its own cookie and its own session. An Admin who also uses the public app signs in twice (derived).
- The API's `CORS_ORIGINS` and the cookie settings must list the admin origin. The public log-in endpoint needs the role refusal in point 3. Both are the group leader's part under the agreed split (minutes 2026-11-18, D2, confirmed on 10 Dec 2026).
- During development the admin app runs on a second local port, for example 8081, with that origin added to `CORS_ORIGINS` (derived).
- Points 6 to 8 change the group leader's admin sign-in work (minutes 2026-11-18, D2, confirmed on 10 Dec 2026): how the first super admin is seeded (no account type), the admin session length and the second authenticator prompt. The access-token guard reads the role from the database on every request (pull request #55, merged on 10 Dec 2026), so removing an Admin takes effect at once.

## Limitation

Two Flutter projects must be kept on the same Flutter version and regenerated from the same contracts; CI checks the contracts, not the look. This decision narrows who can reach the admin screens and the sign-in. It does not stop a stolen Admin password or authenticator, and it does not secure the API: an attacker who can reach the API still faces only the server's role check. A network allowlist needs Admins on known networks or a VPN, which costs convenience [TBC: how many Admins, and from where]. A second app and deployment are more to run for a five-person team. The decision records what the admin dashboard needs, not a security design.
