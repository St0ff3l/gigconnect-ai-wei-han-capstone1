# GigConnect: architecture decision register (v1.2, 16 Nov 2026)

Owner: Abdullah Alata (system architecture). Every diagram, table and chapter section uses the names in this file. If a name changes, change it here first.

## 1. Scope (locked)

| Item | Decision | Source |
| --- | --- | --- |
| Job seekers | University students in Malaysia only: Local Student and International Student. Fresh graduates and freelancers (client deck) are out of scope | Group decision; prototype screens 03–05 |
| Job posters | Individual Poster and Business Poster (a business can add an optional SSM verification) | Client brief (all four user types); prototype 18–29 |
| Job types | SHORT_TERM (one day, e.g. event crew) and LONG_TERM (one semester, about 4 months) | Group decision |
| Payment model | Poster pays when accepting a worker; funds held; released to student on approved completion. Held by a licensed payment gateway, never by GigConnect | Group decision; ADR-05 |
| Clients | One Flutter codebase for iOS, Android and web | Leader decision 16 Nov 2026 (D-04); ADR-13, which supersedes ADR-02 |
| Admin role | Light admin. Verification stays automated and disputes stay rule-based first; an Admin reviews the verification cases automation cannot decide, resolves disputes outside BR-10, and suspends or reinstates accounts. Scope: `docs/admin-scope.md` | Leader decision 16 Nov 2026 (D-03); ADR-14, which supersedes ADR-09 |
| Out of scope | Chat (prototype shows a toast), ML matching, timetable clash detection, back-office features beyond the light admin (analytics, content management), real money in the prototype | Client constraints: "No advanced AI", "No fully commercial payment system" |

## 2. Actors

| Actor | Type | Notes |
| --- | --- | --- |
| User | Abstract primary | Parent of Student and Poster; owns shared use cases |
| Student | Abstract primary | Parent of Local Student and International Student |
| Local Student | Primary | |
| International Student | Primary | Sees compliance process, verification status and approval status only (client constraint). The platform never encodes work-eligibility rules |
| Poster | Abstract primary | Parent of Individual Poster and Business Poster |
| Individual Poster | Primary | ID + selfie verification |
| Business Poster | Primary | Can add an optional SSM registration check (badge only) |
| Admin | Primary | GigConnect team member with the admin role (ADR-14). No public sign-up; works in the web build. A super admin is an Admin with one extra permission: adding and removing Admin accounts (UC28); the first is created by a seed script at setup (`docs/admin-scope.md`) |
| Payment Gateway | External system | Licensed PSP; sandbox in Capstone 2, MockPaymentAdapter in the prototype |
| eKYC Provider | External system | ID document OCR, selfie liveness and face match |
| SSM Registry | External system | Business registration lookup [VERIFY-MY: confirm an API or e-Info service exists for this] |
| University International Office | External actor | Confirms an international student's eligibility through a signed one-time link; no dashboard |
| Maps API | External system | Geocoding and map tiles |
| Push/Email Service | External system | Firebase Cloud Messaging (Android, iOS through APNs, and web) and transactional email |
| AI chat provider | External system | Large language model API behind a port for the students' profile chat (verification minutes D7 to D9); tests use a mock. Whether it is accepted under "No advanced AI", and the transfer of what students type to a provider outside Malaysia, are still open (verification minutes A4; OI-13) [VERIFY-MY] |
| Scheduler | Time actor | Fires timers: auto-release, no-show detection, reservation expiry, verification expiry |

## 3. Modules (bounded contexts of the modular monolith)

| ID | Module | Owns (tables) | Publishes events |
| --- | --- | --- | --- |
| M1 | Identity & Profile | users, student_profiles, poster_profiles, universities, consent_records, device_tokens | UserRegistered |
| M2 | Verification | verification_cases, documents | VerificationApproved, VerificationRejected, VerificationExpired |
| M3 | Jobs | jobs | JobPublished, JobFilled, JobCancelled |
| M4 | Applications | applications, bookings, work_periods | ApplicationSubmitted, WorkerAccepted, BookingCancelled, NoShowRecorded |
| M5 | Attendance | check_ins, submissions | CheckedIn, CompletionSubmitted |
| M6 | Payments | payments, ledger_accounts, ledger_transactions, ledger_entries, payouts, webhook_events | PaymentHeld, PaymentReleased, PaymentRefunded, PaymentFrozen |
| M7 | Reviews | reviews | ReviewSubmitted |
| M8 | Trust & Safety | reports | ReportFiled, AccountSuspended |
| M9 | Notifications | notifications | none (consumer only) |
| Shared kernel | Platform | outbox_events, audit_logs | |

Rule: a module reads or writes only its own tables. Cross-module calls go through the other module's application service interface or through outbox events. Admin actions (ADR-14) are not a module: they call the owning module's application service and are written to audit_logs.

## 4. Canonical glossary

| Term in system | Meaning | UI wording |
| --- | --- | --- |
| Job | A posting by a Poster with 1–10 spots | "gig" (student side), "job" (poster side) |
| Application | A Student's request to work a Job (pre-hire) | "Applied" |
| Booking | Created when a Poster accepts an Application and payment is held (post-hire) | "Upcoming", "Accepted · RM96 held" |
| WorkPeriod | A payable unit of a Booking. SHORT_TERM = 1 period; LONG_TERM = 1 period per calendar month | not shown |
| Payment | One escrow hold for one WorkPeriod at the gateway | "held", "released" |
| CheckIn | A QR scan at the job location | "Checked in 7:58am" |
| Submission | Completion checklist + proof photo for a WorkPeriod | "Submit completion" |
| VerificationCase | One verification attempt of a given type for a user | "Pending review", "Verified", "SSM verified" |
| Report | A safety or dispute report | "Report a problem" |
| Reliability score | Rule-based score from completion rate, on-time rate and ratings | "98% On time", rating |

Money is stored as integer sen (RM1.00 = 100). All timestamps are UTC `timestamptz`; display in Asia/Kuala_Lumpur.

## 5. State machines (names used everywhere)

| Entity | States | Key transitions |
| --- | --- | --- |
| Job | DRAFT, OPEN, FILLED, IN_PROGRESS, COMPLETED, CANCELLED, EXPIRED, SUSPENDED | publish (poster verified) → OPEN; spots full → FILLED; booking cancelled → OPEN; start time reached → IN_PROGRESS or EXPIRED (0 bookings); all bookings terminal → COMPLETED |
| Application | SUBMITTED, ACCEPTED, DECLINED, WITHDRAWN, EXPIRED | accept + payment held → ACCEPTED; job filled/cancelled/started → EXPIRED |
| Booking | PENDING_PAYMENT, CONFIRMED, IN_PROGRESS, AWAITING_APPROVAL, COMPLETED, DISPUTED, CANCELLED, NO_SHOW, PAYMENT_FAILED | hold succeeds → CONFIRMED; first check-in → IN_PROGRESS; submission → AWAITING_APPROVAL; approve or 48 h timeout → COMPLETED (last period) |
| Payment | INITIATED, HELD, FROZEN, RELEASED, REFUNDED, FAILED | gateway confirms → HELD; report → FROZEN; approve/auto → RELEASED; cancel/no-show → REFUNDED; admin dispute decision → RELEASED or REFUNDED |
| VerificationCase | PENDING, IN_REVIEW, APPROVED, REJECTED, EXPIRED | provider/university result or admin decision → APPROVED or REJECTED; validity end → EXPIRED |

## 6. Business rules (rule engine first; the light admin handles what the rules cannot, ADR-14)

| ID | Rule |
| --- | --- |
| BR-01 | A Student can apply only when STUDENT_ID and IDENTITY cases are APPROVED; an International Student also needs INTL_COMPLIANCE APPROVED |
| BR-02 | A Poster can publish only when IDENTITY is APPROVED. A Business Poster's SSM check is optional: an approved SSM adds the "SSM verified" badge and is not needed to publish (leader decision D3, 16 Nov 2026) |
| BR-03 | Accepting reserves a spot for 15 min while the payment is INITIATED; on timeout or failure the spot is freed |
| BR-04 | A Job never has more active Bookings than spots_total (enforced in one database transaction with a row lock) |
| BR-05 | Platform fee 10% of the WorkPeriod amount, charged to the Poster on top; the Student receives the full amount [assumption: confirm with business team] |
| BR-06 | Auto-release: if the Poster neither approves nor reports within 48 h of a Submission, the Payment is RELEASED |
| BR-07 | No-show: no CheckIn within 30 min of start → Poster may mark NO_SHOW → Payment REFUNDED; Student reliability penalised |
| BR-08 | Cancellation: Student ≥ 24 h before start → free; < 24 h → reliability penalty. Poster cancels → full refund to Poster |
| BR-09 | A Report on a Booking in IN_PROGRESS or AWAITING_APPROVAL sets the Payment to FROZEN and the Booking to DISPUTED |
| BR-10 | Dispute rule: evidence of CheckIn + Submission → release after 72 h unless the Poster's report category is "Worker did not show up" with no CheckIn → refund. Anything else goes to the admin dispute queue, and the Payment stays FROZEN until an Admin releases or refunds it (ADR-14) |
| BR-11 | Three Reports from distinct verified users within 30 days → account SUSPENDED and its OPEN Jobs SUSPENDED; an Admin may reinstate them (ADR-14) |
| BR-12 | Reliability score = 0.4 × completion rate + 0.3 × on-time rate + 0.3 × (average stars / 5), shown after 3 completed bookings |
| BR-13 | Check-in QR is a signed token (job_id, 30 s window); the server also checks the Student is within 200 m of the job location |
| BR-14 | Raw ID images are deleted 30 days after the verification decision; only the decision, provider reference and hash are kept [VERIFY-MY: retention period against PDPA guidance] |

## 7. Functional requirements

| ID | Requirement | Module | Priority |
| --- | --- | --- | --- |
| FR-01 | Register with account type (local student, international student, individual poster, business poster) and record PDPA consent | M1 | Core |
| FR-02 | Sign in with email and password; students confirm their university email by OTP | M1 | Core |
| FR-03 | Student verification: upload student ID card and selfie; automated eKYC check | M2 | Core |
| FR-04 | Poster verification: ID and selfie; a business can also add an SSM number and certificate, checked against the SSM Registry, for the "SSM verified" badge (optional, BR-02) | M2 | Core |
| FR-05 | International student compliance: request confirmation from the University International Office; show only process, verification status and approval status | M2 | Core |
| FR-06 | Manage profile (skills, photo; business details) | M1 | Core |
| FR-07 | Post a job in three steps (basics, when and where, pay and review), short-term or long-term, 1–10 spots | M3 | Core |
| FR-08 | Browse jobs on a map and a list with filters (job type, category, pay, date, distance) and rule-based "Top matches" | M3 | Core |
| FR-09 | View job detail with poster verification badge and safety banner | M3 | Core |
| FR-10 | Apply for a job with availability confirmation and an optional note | M4 | Core |
| FR-11 | View applicants and applicant profiles (rating, completed gigs, on-time %, verification) | M4 | Core |
| FR-12 | Accept or decline an applicant; accepting holds payment through the Payment Gateway | M4, M6 | Core |
| FR-13 | Withdraw an application or cancel a booking under BR-08 | M4 | Core |
| FR-14 | Check in by scanning the poster's QR code at the job location (BR-13) | M5 | Core |
| FR-15 | Submit completion with checklist and proof photo | M5 | Core |
| FR-16 | Approve completion and release payment; auto-release under BR-06 | M5, M6 | Core |
| FR-17 | Wallet: available and held balances, earnings history, payout to bank | M6 | Core |
| FR-18 | Rate and review the other party after completion | M7 | Core |
| FR-19 | Report a problem with role-specific categories and evidence (BR-09, BR-10) | M8 | Core |
| FR-20 | Enforce automated trust rules (BR-07, BR-11, BR-12) | M8 | Core |
| FR-21 | Notify users by push, email and in-app inbox on status changes | M9 | Core |
| FR-22 | Long-term bookings: one WorkPeriod per month, each funded and released separately | M4, M6 | Optional |
| FR-23 | Account deletion and personal data export | M1 | Value added |
| FR-24 | Admin: review verification cases that automation cannot decide, resolve disputes outside BR-10 (release or refund), suspend and reinstate accounts and jobs, view reports and the audit log (ADR-14) | M1, M2, M6, M8 | Core |

## 8. Non-functional requirements (lecturer's list plus measurable targets)

| ID | Category | Target |
| --- | --- | --- |
| NFR-01 | Performance | p95 ≤ 300 ms for reads and ≤ 800 ms for writes excluding gateway time; radius search over 10,000 jobs ≤ 500 ms p95 |
| NFR-02 | Scalability | 10× the year-1 target (1,000 users, 500 jobs/month) on two stateless API instances; scale out without code change |
| NFR-03 | Consistency | Every money movement is a balanced double-entry ledger transaction (sum of entries = 0); balances derived from the ledger |
| NFR-04 | Concurrency control | Zero overbooking under concurrent accepts (BR-04); one hold per idempotency key |
| NFR-05 | Security | TLS 1.2+ (prefer 1.3); Argon2id password hashing; 15-min access JWT with rotating refresh token; RBAC + ownership checks; OWASP ASVS Level 2 as the checklist |
| NFR-06 | Privacy | PDPA 2010 consent, purpose limitation and retention (BR-14); documents encrypted at rest; pre-signed URLs expire in 5 min [VERIFY-MY] |
| NFR-07 | Real-time | Status-change notification delivered within 10 s (p95) |
| NFR-08 | Fault tolerance | 99.5% monthly availability; a gateway outage loses no state (outbox, retries, 15-min reconciliation job) |
| NFR-09 | Usability | SUS ≥ 70 in the prototype test; apply in ≤ 3 taps from job detail |
| NFR-10 | Flexibility / adaptability | Payment, eKYC, SSM, maps and push behind ports; changing provider changes one adapter |
| NFR-11 | Maintainability | Module boundary rule (section 3) enforced by lint rule; ≥ 70% unit coverage on domain services |
| NFR-12 | Auditability | Every money and verification state change written to an append-only audit log |

## 9. Architecture decisions (ADR summaries)

| ADR | Decision | Rejected alternatives | Consequence |
| --- | --- | --- | --- |
| [ADR-01](adr/ADR-01-modular-monolith.md) | Modular monolith, layered inside each module, ports and adapters for external systems | Microservices; BaaS (Supabase/Firebase); plain layered monolith | One deployable and one database for a 5-person team; modules can be extracted later; needs discipline on boundaries |
| [ADR-02](adr/ADR-02-expo-single-client.md) | **Superseded by ADR-13 (16 Nov 2026).** React Native (Expo) for iOS, Android and web | Flutter; native; separate web app | One TypeScript codebase shared with the API; web UX is less tailored |
| [ADR-03](adr/ADR-03-nestjs-api.md) | NestJS (TypeScript) API | Express; Spring Boot; Django | Module system maps onto bounded contexts; DI enables adapters; API and worker share one language |
| [ADR-04](adr/ADR-04-postgresql-postgis.md) | PostgreSQL 16 + PostGIS | MongoDB; MySQL | ACID for money; GiST index for radius search; JSONB where flexible |
| [ADR-05](adr/ADR-05-gateway-held-funds-ledger.md) | Funds held by a licensed gateway; GigConnect keeps a double-entry ledger | Platform-held wallet | Avoids holding third-party funds [VERIFY-MY: BNM licensing]; depends on gateway escrow/marketplace features |
| [ADR-06](adr/ADR-06-redis-bullmq.md) | Redis + BullMQ for cache, rate limits and delayed jobs (timers) | Cron only; RabbitMQ | Timers survive restarts; one more component to run |
| [ADR-07](adr/ADR-07-transactional-outbox.md) | Transactional outbox for domain events | Direct calls to push/email inside transactions | At-least-once delivery; consumers must be idempotent |
| [ADR-08](adr/ADR-08-private-object-storage.md) | S3-compatible private bucket, SSE encryption, pre-signed URLs | Files in the database | Cheap, scalable; needs lifecycle rules for BR-14 |
| [ADR-09](adr/ADR-09-no-admin-role.md) | **Superseded by ADR-14 (16 Nov 2026).** No admin role; automated verification and rule-based disputes | Admin dashboard | Smaller scope; false rejections and unresolved disputes have no human review (stated limitation; eKYC face-match error can differ across demographic groups) |
| [ADR-10](adr/ADR-10-rule-based-matching.md) | Rule-based matching | ML ranking | Explainable, meets "no advanced AI"; weaker personalisation |
| [ADR-11](adr/ADR-11-rest-openapi-webhooks.md) | REST/JSON + OpenAPI 3.1; HMAC-signed webhooks | GraphQL; gRPC | Simple for mobile and web; contract-first testing |
| [ADR-12](adr/ADR-12-malaysian-cloud-region.md) | Docker containers on a managed cloud in a Malaysian region | On-premise; serverless functions | Data stays in-country [VERIFY: AWS Asia Pacific (Malaysia) region; VERIFY-MY: PDPA cross-border rules] |
| [ADR-13](adr/ADR-13-flutter-single-client.md) | Flutter for iOS, Android and web from one codebase; admin screens in the web build | React Native (Expo) (ADR-02); native; separate web app | Pixel-level control to match the Figma screens; client types generated from the OpenAPI contract instead of shared TypeScript; push through FCM on all three platforms |
| [ADR-14](adr/ADR-14-light-admin-role.md) | Light admin role: verification review, disputes outside BR-10, account suspension | No admin (ADR-09); full admin dashboard | Gives false rejections and unresolved disputes a human review; adds a high-privilege role that must be audited (NFR-12) |
| [ADR-15](adr/ADR-15-development-stack.md) | One repository (`api/`, `app/`); Prisma 7; Flutter Bloc + GoRouter; Docker Compose for local PostgreSQL + PostGIS, Redis and Mailpit | Drizzle, TypeORM; Riverpod; native installs, OrbStack | Same setup on Windows and macOS; PostGIS search and row locks need raw SQL in Prisma |
| [ADR-16](adr/ADR-16-admin-work-data-owners.md) | **Proposed (waiting for both decision makers).** Proposed admin work data goes to the module that owns its subject: suspension appeals to M8; data requests and universities to M1; job limits to M3; the platform fee to M6; support requests to M8 until a support channel is decided. Only case claims and internal notes go to the shared kernel; a claim is advisory and does not stop another Admin deciding. The admin stays a role (ADR-14) | A new Admin module for all admin work data; a new Support module for support requests | No new module or container; the shared kernel grows beyond `outbox_events` and `audit_logs`; amends ADR-14's scope only if both decision makers agree |
| [ADR-17](adr/ADR-17-separate-admin-entrance.md) | **Accepted 10 Dec 2026 by both decision makers.** The admin dashboard is its own Flutter web app in this repository (`admin/`), with its own project, CI job and address; it shares the API contract (`api/openapi.json`) and the brand tokens with the public app, not code. Admin sign-in exists only there and the public log-in refuses admin accounts; the admin address and admin API paths are reachable only from an allowlist in production. Admin accounts have no marketplace profile, admin sessions are short with the authenticator asked again before money and admin-account actions, and admin sign-ins are audited. The server role check (NFR-05) stays the control | A second entry point of the public app; same build with a role gate (ADR-13, ADR-14 as written); a separate repository | One repository, one API, one database; a second Flutter project and deployment; admin widgets kept in step with the public look by hand; amends ADR-13 and `docs/admin-scope.md` (to follow in a later pull request) |

This table is the master. One file per decision, with Context, Decision, Alternatives, Consequences and Limitation, is in [adr/](adr/ADR-000-index.md). Change this table first, then the ADR file, in the same pull request.

## 10. Assumptions to confirm with the group

1. Platform fee charged to the poster on top (BR-05). The business deck says 10% commission but not who pays. **Resolved 16 Nov 2026 (D-01): yes.**
2. Long-term jobs paid monthly per WorkPeriod (FR-22). Holding a full semester's pay upfront (e.g. 16 weeks × 15 h × RM16 = RM3,840) is unrealistic for a café. **Resolved 16 Nov 2026 (D-02): yes; built after the SHORT_TERM core loop.**
3. No admin (ADR-09). Examiners will ask who resolves a dispute; the answer is BR-10 plus a stated limitation. **Resolved 16 Nov 2026 (D-03): no; light admin, ADR-14.**
4. One Expo codebase serves web (ADR-02). If the web developer is building a separate web front end, the container diagram changes. **Resolved 16 Nov 2026 (D-04): one codebase, but Flutter instead of Expo; ADR-13.**

## 11. Notation per artefact

| Artefact | Notation |
| --- | --- |
| Use case, activity, state machine, sequence, class, deployment | UML 2.5 |
| Data flow | Gane–Sarson DFD, context + Level 1 |
| Architecture | C4 model (context, container, component) |
| Database | Crow's foot ERD, physical (PostgreSQL types) |

## 12. Sharing rule (chapter deck, slide 19)

Shared with the group: use case diagram, DFDs, system flow (activity diagrams), C4 context and container. Everything else (alternatives matrix, component diagram, ERD, class diagram, state machines, sequence diagrams, API catalogue, deployment, security, NFR tactics, test design, traceability) is Abdullah's individual Chapter 3/4 content and must not appear in a teammate's report. Confirm with the group that nobody else is writing backend, database or API design.
