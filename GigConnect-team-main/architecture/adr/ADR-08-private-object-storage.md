# ADR-08: S3-compatible private bucket, server-side encryption, pre-signed URLs

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Users upload ID cards and selfies (FR-03, FR-04), SSM certificates (FR-04), proof photos (FR-15) and report evidence (FR-19).
- Raw ID images are deleted 30 days after the verification decision (BR-14) [VERIFY-MY: retention period against PDPA guidance] (register §6).
- Documents are encrypted at rest and pre-signed URLs expire in 5 min (NFR-06) [VERIFY-MY] (register §8).

## Decision

An S3-compatible private bucket with server-side encryption. Clients upload and download through short-lived pre-signed URLs.

## Alternatives

Files stored in the database (register §9).

## Consequences

Cheap and scalable; BR-14 needs lifecycle rules (register §9).

## Limitation

BR-14 compliance depends on lifecycle rules and a deletion job actually running. A configuration error leaves ID images in storage past 30 days. A leaked pre-signed URL can be used by anyone until it expires (5 min under NFR-06). Derived from the decision.
