# Minutes: design direction

- Date and time: 4 Dec 2026, time not recorded
- Place / platform: not recorded
- Chair: not recorded
- Minute-taker: not recorded (to complete)
- Present: not recorded (to complete). The decision was reached in discussion between Ahmad, Abdullah and the other members, as reported by Abdullah on 4 Dec 2026
- Absent (with or without apology): not recorded

## Agenda

1. Choice of visual design direction for the application.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | Direction A "Soft Signal" is the visual design direction for the application. It replaces Direction G "Mint Ink" as the design reference. Figma file: https://www.figma.com/design/6ZmbnhZYnTdJxoIqVrg70c/GigConnect-%C2%B7-Direction-A-design?node-id=0-1 | Design system, `branding/guidelines.md`, `branding/tokens.json`, `app/lib/core/theme/` | The group: Ahmad, Abdullah and the other members (as reported by Abdullah on 4 Dec 2026; attendance to be confirmed in this file) |

## Consequences not yet done

- `branding/tokens.json`, `branding/guidelines.md` and `app/lib/core/theme/tokens.g.dart` now carry Direction A values (see actions A1 and A2). The generated file was produced by `app/tool/gen_tokens.dart`, not edited by hand.
- Admin screens use Direction A tokens with no Cil mascot. This is an extrapolation, since the brand pack has no admin specification. Owner confirmation is still needed.
- Brand and legal checks from the Direction A brand pack remain open: trademark search for "GigConnect" at MyIPO [VERIFY-MY], Cil resemblance check [VERIFY], font licences for Fredoka and Plus Jakarta Sans.

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Export Direction A tokens from Figma and replace `branding/tokens.json` and `branding/guidelines.md` | Design owner | | Done in PR #68, merged 4 Dec 2026 (values read from Figma on 4 Dec 2026). A second person has not yet compared them with the Figma frames (see A5) |
| A2 | Regenerate `app/lib/core/theme/tokens.g.dart` from the new tokens and update the app's token names | Frontend owner | | Done in PR #68. `gen_tokens.dart --check`, `dart format`, `flutter analyze` (no issues) and `flutter test` (50 passed, 2 skipped) pass in CI on `main` (commit 0badd83). **Not done:** the app has not been run in a browser or on a device with the new fonts and colours |
| A3 | Record attendance and chair in this file | Minute-taker | | Open |
| A4 | Replace `branding/logo/` SVGs with the Direction A wordmark, reversed wordmark and app icon from the brand pack | Design owner | | Done in this branch's PR: the three files were exported as SVG from the Figma components `brand/lockup-color`, `brand/lockup-reversed` and `brand/app-icon`. The separate brand pack is still not in the repository |
| A5 | Review the [repo] mappings in `branding/guidelines.md` §3.2, §4 and §5 (placeholder, info colour, label size, spacing and radius mapping) against the Figma frames | Design owner and frontend owner | | Open |

## Open questions carried forward

- Confirm the Direction A brand pack's font licences and the trademark search.
- Confirm the admin styling (no Cil, Direction A tokens) with the owner of the admin screens.

## Next meeting

- Date:
- Agenda items:
