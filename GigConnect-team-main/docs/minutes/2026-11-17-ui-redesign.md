# Minutes: UI redesign and rules for new screens

- Date and time: 17 Nov 2026
- Place / platform: decisions given to Claude Code after reviewing the before and after page
- Chair: Ahmad Ali A Algarni (group leader)
- Minute-taker: Ahmad Ali A Algarni
- Present: Ahmad Ali A Algarni
- Absent (with or without apology): Abdullah Alata, Ai Wei Han, Mazihang, Justin Valentino

These are leader decisions, taken in two sittings on the same day: D1 to D3 when the redesign was approved, D4 to D7 when the rebuild of the post-a-job flow started. The leader asked for the 23 built screens to be redesigned using examples from Mobbin and shown before and after. During that work he said the header was the weakest part of the current screens. He then approved the redesign and asked for it to become a rule for every new screen, with the mock-up file kept as the reference.

## Agenda

1. The redesign of the built screens.
2. The header.
3. A rule for new screens.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | The redesign is approved as the look and layout for GigConnect screens. The 23 mock-ups are kept in `design/ui-reference/` as the reference | `design/`, `branding/guidelines.md` | Group leader |
| D2 | Every new screen, and any screen that is rebuilt, follows `design/ui-rules.md` (rules UI-01 to UI-15). Where the Figma frames and the rules disagree on layout, the rules win until Figma is updated | `design/ui-rules.md`, `branding/guidelines.md` §6 | Group leader |
| D3 | The header changes: the mint band stays on main tabs (Home, Me) only. Task screens get a plain bar and a headline in the page (rule UI-01). The sizes the reference adds to the kit are accepted (`design/ui-rules.md`, "Sizes the reference adds") | `branding/guidelines.md` §6 and §7 | Group leader |
| D4 | The screens already built are rebuilt to the reference. The first pull request adds the shared widgets and rebuilds the post-a-job flow: the poster home, the three steps and the job page | FR-07, screens 20 to 23, A2 | Group leader |
| D5 | Job length is shown as two cards, Short-term and Long-term, with a "Coming soon" chip on Long-term. This replaces the toggle that D11 of 16 Nov 2026 kept "as in Figma"; Long-term still cannot be chosen | FR-07, FR-22, screen 21, D11 (16 Nov) | Group leader |
| D6 | Step 3 of posting a job shows one more line under the total: "Up to RM… if all N spots are filled" (the per-worker cost times the spots). It is left out for a job with one spot | FR-07, BR-05, screen 23 | Group leader |
| D7 | "Your jobs" on the poster home gets three filters: Open (open, filled and in-progress jobs), Drafts, and Closed (completed, cancelled, expired and suspended jobs) | FR-07, screen 20 | Group leader |
| D8 | The remaining built screens are rebuilt in this order: verification, then the profile and the AI chat, then sign-up and log in | A2, `docs/handover.md` section 8 | Group leader |
| D9 | Decided 18 Nov 2026. The SSM number and certificate move to their own optional screen, opened from an "SSM verified badge" row on the verification screen | FR-04, screen 19, D3 (16 Nov) | Group leader |
| D10 | Decided 18 Nov 2026. Three lines that state time limits are approved: "We delete your ID photos 30 days after the check", "They have up to 14 days to confirm" and, on the international office's page, "You can answer once. The link stops working after 14 days". As built, the last one names the day the link stops working | BR-14, FR-05, D5 (16 Nov) | Group leader |
| D11 | Decided 18 Nov 2026. "Post a job" is the main button on the poster's "You're verified" screen. The international student's status screen gets a "Build your profile" row under "While you wait" | FR-04, FR-05, FR-06 | Group leader |
| D12 | Decided 18 Nov 2026. A failed check shows tips for a better selfie, the tries read "2 of 3 tries left", and the button says which photo to retake. As built, the button says "Retake photos", because a new try needs both photos | FR-03, screen 31, D6 (16 Nov) | Group leader |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Update the Figma frames and the component kit to match the reference: the two headers and the added sizes | Abdullah (UI/UX) | TBC | Open |
| A2 | Decide when the screens already built are rebuilt to match the reference, and in which order | Group leader | TBC | Done (D4, D8): post a job first, then verification, the profile and AI chat, and sign-up and log in |
| A3 | Add the widgets the rules need to `app/lib/core/widgets/` (plain bar, fixed button area, state chip variants, receipt card) with the first screen that uses them | Whoever builds that screen | With that pull request | Done with the post-a-job rebuild |

## Open questions carried forward

- The reference shows wording that states facts about the service and is not yet in the app: "We delete your ID photos 30 days after the check" (from BR-14), "They have up to 14 days" (verification minutes D5) and "Up to RM422.40 if all 4 spots are filled". Each one is confirmed with the leader when its screen is rebuilt (rule UI-15).
- Some reference screens change how a screen works, not only how it looks: the SSM number and certificate on their own optional screen, filters on the poster home, quick replies in the AI chat, a checklist on the student home, and "Post a job" on the verified screen. Each is confirmed when its screen is rebuilt.
- Two reference screens need data the API does not give yet: a category on each skill (edit profile) and a count of jobs posted (poster profile).
- The reference was not tried with large text sizes, on small phones or with users.

## Next meeting

- Date: TBC
- Agenda items: A1
