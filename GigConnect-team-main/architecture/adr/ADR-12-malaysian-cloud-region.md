# ADR-12: Docker containers on a managed cloud in a Malaysian region

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Privacy: PDPA 2010 consent, purpose limitation and retention (NFR-06).
- The system stores ID documents and selfies used for face matching (FR-03, FR-04).
- The API and worker are stateless containers (diagram 04, C4 L2 note).

## Decision

Docker containers on a managed cloud, in a Malaysian region.

## Alternatives

On-premise; serverless functions (register §9).

## Consequences

Data stays in-country [VERIFY: AWS Asia Pacific (Malaysia) region; VERIFY-MY: PDPA cross-border rules] (register §9). Tracked as OI-05 and OI-06 in [docs/open-items.md](../../docs/open-items.md).

## Limitation

The region choice covers only data hosted by GigConnect. External processors such as the eKYC Provider and the push/email services may process data outside Malaysia. Act 709 s.129 governs those transfers (Act 709, reprint as at 15 Sept 2026, s.129; https://www.pdp.gov.my/wp-content/uploads/2026/10/Akta-709-cetakan-semula-2026-BM.pdf, opened 15 Nov 2026). Each processor's location still has to be checked.
