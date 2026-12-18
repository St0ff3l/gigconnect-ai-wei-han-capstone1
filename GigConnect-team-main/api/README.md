# GigConnect API

NestJS modular monolith (ADR-01, ADR-03) with Prisma 7 on PostgreSQL 16 + PostGIS (ADR-04, ADR-15). Setup and commands: the "Development setup" section of the root `README.md`.

- `src/modules/`: one folder per module M1–M9 (register §3). A module touches only its own tables; other modules call its exported services or use outbox events.
- `src/platform/`: shared kernel (Prisma client, health check).
- `prisma/schema/`: one schema file per module. `schema.prisma` holds the generator and datasource.
- API docs (OpenAPI 3.1, ADR-11): `http://localhost:3000/docs` while the API runs.
- `GET /health` checks the database and PostGIS.
- `prisma/migrations/`: create one with `pnpm db:migrate` (it also regenerates the client); `pnpm db:seed` loads reference data (`prisma/seed.ts`).
- `openapi.json` is the committed contract. Run `pnpm openapi` after changing routes or DTOs; CI checks it.
- Sign-up and login (FR-01, FR-02): `src/modules/identity/auth/`. Codes, login locks and spent refresh tokens live in Redis.
