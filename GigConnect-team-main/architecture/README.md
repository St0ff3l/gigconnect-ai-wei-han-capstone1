# GigConnect system architecture pack (shared subset, 15 Nov 2026)

Owner: Abdullah Alata (system architecture). Every .drawio file opens in draw.io / diagrams.net with one diagram per page tab (on GitHub: open the file, then use draw.io's "Open from GitHub" or download it). `png/` holds a PNG of every page for pasting into the report.

## Contents

| # | File | Pages | Lecturer item (chapter deck slides 12–17) | Shared with group? |
| --- | --- | --- | --- | --- |
| 00 | 00-decision-register.md | — | Scope, FR/NFR list, business rules, ADRs (feeds Ch3 requirements analysis) | Inputs only; teammates write their own text |
| 01 | 01-use-case-diagram.drawio | Student side, poster side, overview, admin side | UML diagrams | **Yes** |
| 02 | 02-data-flow-diagram.drawio | Context (Level 0), Level 1, Level 1 admin flows | Functional modelling, DFD | **Yes** |
| 03 | 03-system-flow-activity.drawio | Gig lifecycle, onboarding and verification | System flow | **Yes** |
| 04 | 04-system-architecture-c4.drawio | C4 L1 context, C4 L2 containers | Architecture design | **Yes** (each member writes it up for their own role) |

Files 05–14 (Abdullah's individual Chapter 3/4 material) are deliberately not in this repository, under the sharing rule in register §12 (chapter deck, slide 19). Numbering gaps are intentional so references stay stable.

Not covered here (other owners or later work): UI/UX wireframes and HCI evaluation (Abdullah's UI/UX role, in Figma), storyboard, feasibility study, stakeholder analysis, and the Chapter 3/4 prose.

## Confirm with the group before the report uses these

1. Platform fee charged to the poster on top of the job value (BR-05). Closed 16 Nov 2026: yes.
2. Long-term jobs paid monthly per WorkPeriod (FR-22). Closed 16 Nov 2026: yes.
3. No admin role (ADR-09): who answers "who resolves a dispute?" in Q&A. Closed 16 Nov 2026: light admin (ADR-14).
4. One Expo codebase for web (ADR-02), versus a separate web front end by the web developer. Closed 16 Nov 2026: one Flutter codebase (ADR-13).
5. Nobody else writes backend, database or API design in their Chapters 3–4 (sharing rule, slide 19). Closed 16 Nov 2026: yes.

## Open verification items

Items tagged [VERIFY] or [VERIFY-MY] in 00-decision-register.md (SSM lookup service, PDPA retention and cross-border rules, BNM licensing, AWS Malaysia region) are tracked in `docs/open-items.md`. Items in the individual material are tracked privately by Abdullah. Check them with the supervisor or primary sources before they go into the report.
