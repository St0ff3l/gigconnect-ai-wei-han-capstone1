# ADR-11: REST/JSON with OpenAPI 3.1; HMAC-signed webhooks

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- One client codebase serves mobile and web (ADR-02).
- The Payment Gateway is an external system (register §2) that reports payment outcomes asynchronously (ADR-05).

## Decision

A REST/JSON API described in OpenAPI 3.1. Inbound gateway webhooks are verified with HMAC signatures.

## Alternatives

GraphQL; gRPC (register §9).

## Consequences

Simple for mobile and web, and allows contract-first testing (register §9).

## Limitation

The server fixes the response shapes, so a composite screen may need several calls or a purpose-built endpoint. That is the trade-off accepted against GraphQL. Webhook integrity depends on keeping the signing secret secure and on checking every signature. Derived from the decision.
