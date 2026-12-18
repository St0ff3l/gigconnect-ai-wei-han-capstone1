# ADR-15: Development stack: Prisma, Bloc + GoRouter, Docker Compose

- Status: Accepted (leader decision, 16 Nov 2026; decision register v1.2).
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- ADR-03 (NestJS), ADR-04 (PostgreSQL + PostGIS) and ADR-13 (Flutter) left the database library, the Flutter state management and the local setup open.
- Team members work on both Windows and macOS. The group leader's requirement: the setup must be easy for both.
- Accepting a worker needs a row lock (BR-04, NFR-04), and browsing needs a PostGIS radius search (FR-08, NFR-01).
- The app routes three roles: student, poster and admin (ADR-14).

## Decision

1. **Code layout:** one repository. `api/` holds the NestJS API and worker; `app/` holds the Flutter app.
2. **Database library:** Prisma 7 with the `pg` driver adapter. One schema file per module under `api/prisma/schema/`, so a module's tables sit in its own file (register §3).
3. **Flutter:** Bloc (`flutter_bloc`) for state and GoRouter for routes.
4. **Local services:** Docker Compose (`docker-compose.yml` at the repository root) runs PostgreSQL 16 + PostGIS 3.5, Redis 7 and Mailpit. Docker Desktop runs it on both Windows (WSL 2) and macOS.
5. **Tooling versions:** Node 22 or later (`.nvmrc`), pnpm 10 (`packageManager` in `api/package.json`), Flutter 3.47.2 (pinned in CI).
6. **Line endings:** LF everywhere (`.gitattributes`, `.editorconfig`), so Windows and macOS produce the same files.

## Alternatives

- Drizzle (SQL-first, native PostGIS and row locks); TypeORM.
- Riverpod for Flutter state.
- Native installs (Homebrew on macOS, installers on Windows) instead of containers; OrbStack (macOS only).

## Consequences

- Prisma has no PostGIS column type and no `SELECT … FOR UPDATE` in its query API, so radius search (FR-08) and the accept lock (BR-04) are written as raw SQL (`$queryRaw`) inside the Jobs and Applications modules (derived).
- Every teammate runs the same database and Redis versions with one command, whatever their operating system (derived).
- CI runs lint, type checks, unit and end-to-end tests for the API, and format, analyze, tests and the brand-token check for the app, on every pull request (`.github/workflows/ci.yml`).

## Limitation

Raw SQL bypasses Prisma's type checking, so those queries need their own tests. Docker Desktop needs WSL 2 on Windows and a few gigabytes of disk. The local PostGIS image (`imresamu/postgis`) is a community multi-arch build, because the official `postgis/postgis` image is amd64 only; CI uses the official image (derived).
