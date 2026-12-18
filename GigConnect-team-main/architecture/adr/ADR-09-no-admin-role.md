# ADR-09: No admin role; automated verification and rule-based disputes

- Status: **Superseded by [ADR-14](ADR-14-light-admin-role.md)** (leader decision 16 Nov 2026, D-03). Kept for the record; the text below describes the earlier decision.
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Group decision, 15 Nov 2026: no admin role. Verification is automated (eKYC Provider, SSM Registry, University International Office confirmation), and rules resolve disputes (register §1).
- An admin console is out of scope (register §1).
- Rules that replace admin judgement: BR-09 (a report freezes payment), BR-10 (dispute rule), BR-11 (automatic suspension after three reports), BR-12 (reliability score) (register §6).

## Decision

No admin role. Verification is automated and disputes are resolved by rules.

## Alternatives

Admin dashboard (register §9).

## Consequences

Smaller scope (register §9). Cases outside BR-10 go to a support email and are out of system scope (BR-10).

## Limitation

False rejections and unresolved disputes get no human review inside the system (register §9). eKYC face-match error can differ across demographic groups (register §9) [VERIFY: candidate source Grother, Ngan & Hanaoka (2019), *Face Recognition Vendor Test Part 3: Demographic Effects*, NISTIR 8280, https://doi.org/10.6028/NIST.IR.8280; publication record opened on www.nist.gov, report text not yet read].
