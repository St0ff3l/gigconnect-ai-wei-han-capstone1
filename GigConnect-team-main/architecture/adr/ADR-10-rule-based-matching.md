# ADR-10: Rule-based matching

- Status: Accepted (decision register v1.1, 15 Nov 2026)
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Client constraint: "No advanced AI". ML matching is out of scope (register §1).
- Students see rule-based "Top matches" in browse (FR-08).
- The reliability score is a fixed formula (BR-12).

## Decision

Rule-based matching.

## Alternatives

ML ranking (register §9).

## Consequences

Explainable and compliant with "no advanced AI", but weaker personalisation (register §9).

## Limitation

Weaker personalisation (register §9). Ranking quality is bounded by hand-set rules and weights, which have not yet been tuned against data (derived).
