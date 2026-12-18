# ADR-13: One Flutter codebase for iOS, Android and web

- Status: Accepted (leader decision, 16 Nov 2026, D-04; decision register v1.2). Supersedes [ADR-02](ADR-02-expo-single-client.md).
- Master record: [00-decision-register.md §9](../00-decision-register.md#9-architecture-decisions-adr-summaries). If this file and the register disagree, the register wins.

## Context

- Three client surfaces are in scope: iOS, Android and web (register §1, "Clients").
- D-04 asked whether one Expo codebase should serve all three. The group leader answered on 16 Nov 2026: one codebase, built in Flutter instead of Expo ([minutes](../../docs/minutes/2026-11-16-pending-decisions.md)).
- The light admin works in the web build (ADR-14).
- Usability target: SUS ≥ 70 in the prototype test; apply in ≤ 3 taps from job detail (NFR-09).

## Decision

Flutter (Dart) for iOS, Android and web, from one codebase. The admin screens are part of the web build, behind the admin role.

## Alternatives

React Native (Expo) (ADR-02, superseded); native (separate iOS and Android apps); a separate web app.

## Consequences

- The reason recorded for the decision is the leader's decision (D-04). The points below follow from it (derived).
- Flutter draws every pixel itself, so the 390 × 844 Figma screens and `branding/tokens.json` can be matched exactly.
- The client no longer shares TypeScript types with the API (ADR-02's main benefit). The Dart API client is generated from the OpenAPI 3.1 contract (ADR-11), so the contract stays the single source.
- Push notifications go through Firebase Cloud Messaging, which covers Android, iOS (through APNs) and web. Register §2 "Push/Email Service" changes accordingly.
- The C4 container diagram (04) labelled the app container "React Native (Expo), TypeScript". It is now relabelled "Flutter (Dart)", and its PNG re-exported.
- `branding/tokens.json` gives each text style its font family (Fredoka or Plus Jakarta Sans) and a numeric weight, which is the form Flutter uses. `app/tool/gen_tokens.dart` turns them into `TextStyle`s.

## Limitation

The Flutter web build renders to a canvas: the first load is larger than a plain web page, search engines cannot index it, and text selection and screen-reader support are less native than HTML. The app sits behind a login, so indexing does not matter, but accessibility must be checked in the SUS test. On web, the refresh token (NFR-05) cannot be kept in secure device storage and needs an httpOnly cookie instead. The team works in two languages, Dart for the client and TypeScript for the API (derived).
