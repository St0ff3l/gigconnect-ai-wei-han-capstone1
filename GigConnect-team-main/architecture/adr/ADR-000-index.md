# ADR-000: Architecture decision record index

The master list is [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). These files expand each register row into Context, Decision, Alternatives, Consequences and Limitation. They change no decision. If a file and the register disagree, the register wins. To change a decision, edit the register first, then the ADR file, in the same pull request.

| ADR | Decision | Status | File |
| --- | --- | --- | --- |
| ADR-01 | Modular monolith, ports and adapters | Accepted | [ADR-01-modular-monolith.md](ADR-01-modular-monolith.md) |
| ADR-02 | React Native (Expo) for iOS, Android and web | Superseded by ADR-13 (16 Nov 2026) | [ADR-02-expo-single-client.md](ADR-02-expo-single-client.md) |
| ADR-03 | NestJS (TypeScript) API | Accepted | [ADR-03-nestjs-api.md](ADR-03-nestjs-api.md) |
| ADR-04 | PostgreSQL 16 + PostGIS | Accepted | [ADR-04-postgresql-postgis.md](ADR-04-postgresql-postgis.md) |
| ADR-05 | Licensed gateway holds funds; double-entry ledger | Accepted | [ADR-05-gateway-held-funds-ledger.md](ADR-05-gateway-held-funds-ledger.md) |
| ADR-06 | Redis + BullMQ for cache, rate limits, timers | Accepted | [ADR-06-redis-bullmq.md](ADR-06-redis-bullmq.md) |
| ADR-07 | Transactional outbox | Accepted | [ADR-07-transactional-outbox.md](ADR-07-transactional-outbox.md) |
| ADR-08 | Private S3-compatible bucket, SSE, pre-signed URLs | Accepted | [ADR-08-private-object-storage.md](ADR-08-private-object-storage.md) |
| ADR-09 | No admin role; rule-based disputes | Superseded by ADR-14 (16 Nov 2026) | [ADR-09-no-admin-role.md](ADR-09-no-admin-role.md) |
| ADR-10 | Rule-based matching | Accepted | [ADR-10-rule-based-matching.md](ADR-10-rule-based-matching.md) |
| ADR-11 | REST/JSON + OpenAPI 3.1; HMAC webhooks | Accepted | [ADR-11-rest-openapi-webhooks.md](ADR-11-rest-openapi-webhooks.md) |
| ADR-12 | Docker on a managed cloud in a Malaysian region | Accepted | [ADR-12-malaysian-cloud-region.md](ADR-12-malaysian-cloud-region.md) |
| ADR-13 | Flutter for iOS, Android and web | Accepted (leader decision, 16 Nov 2026) | [ADR-13-flutter-single-client.md](ADR-13-flutter-single-client.md) |
| ADR-14 | Light admin role | Accepted (leader decision, 16 Nov 2026) | [ADR-14-light-admin-role.md](ADR-14-light-admin-role.md) |
| ADR-15 | Development stack: Prisma, Bloc + GoRouter, Docker Compose | Accepted (leader decision, 16 Nov 2026) | [ADR-15-development-stack.md](ADR-15-development-stack.md) |
| ADR-16 | Owners of the proposed admin work data | Proposed (waiting for both decision makers; minutes 2026-11-18-admin-scope-extension) | [ADR-16-admin-work-data-owners.md](ADR-16-admin-work-data-owners.md) |
| ADR-17 | A separate admin app and entrance | Accepted (10 Dec 2026) | [ADR-17-separate-admin-entrance.md](ADR-17-separate-admin-entrance.md) |

## Source labels used in the ADR files

- "(register §n)": quoted or paraphrased from the decision register.
- "(derived)": a consequence that follows logically from the decision. It has no external source.
- Web sources give the URL and the date opened.
