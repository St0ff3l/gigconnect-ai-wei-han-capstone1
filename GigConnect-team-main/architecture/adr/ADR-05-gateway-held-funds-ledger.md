# ADR-05: Funds held by a licensed gateway; GigConnect keeps a double-entry ledger

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Payment model: the poster pays when accepting a worker, the funds are held, and they are released to the student on approved completion. A licensed payment gateway holds them, never GigConnect (register §1).
- Client constraint: "No fully commercial payment system" (register §1, out of scope). The prototype uses a MockPaymentAdapter (register §2).
- Every money movement is a balanced ledger transaction (NFR-03).

## Decision

A licensed gateway holds the funds. GigConnect keeps a double-entry ledger that records payment states. It does not hold balances of its own.

## Alternatives

Platform-held wallet (register §9).

## Consequences

- Avoids holding third-party funds [VERIFY-MY: BNM licensing] (register §9). Tracked as OI-04 in [docs/open-items.md](../../docs/open-items.md).
- Depends on the gateway's escrow or marketplace features (register §9).

## Limitation

No gateway has yet been confirmed to support hold-then-release for this flow, including for monthly long-term WorkPeriods (FR-22). The ADR depends on the gateway's escrow or marketplace features (register §9), so the hold mechanism is still open.
