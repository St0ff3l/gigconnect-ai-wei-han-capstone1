# UI rules for building screens

These rules apply to every new screen and to any screen that is rebuilt. They come from the redesign the group leader approved on 17 Nov 2026 (`docs/minutes/2026-11-17-ui-redesign.md`). The colours, sizes and component values were updated on 5 Dec 2026 for Direction A "Soft Signal" (`docs/minutes/2026-12-04-design-direction.md`), reading the Direction A Figma file (`design/figma-links.md`).

- **Values** (colours, type, spacing, radius) come from `branding/tokens.json`, as before.
- **Layout and behaviour** come from this file.
- **What a finished screen looks like** is in the Direction A Figma file. `design/ui-reference/` holds 23 reference screens as one HTML file and as PNGs; they are Direction G artwork, so use them for layout and wording only, not for colours, fonts or logo.

Where the Figma frames and this file disagree on layout, this file wins until the Figma file is updated (minutes D2). Where a rule and a requirement in `architecture/00-decision-register.md` disagree, the register wins: stop and ask the group leader.

## How to use this file

1. Before building a screen, open `design/ui-reference/README.md` and find the reference screen closest to yours.
2. Build it with the widgets in `app/lib/core/widgets/`. If a pattern below has no widget yet, add the widget there first, then use it.
3. Before opening the pull request, go through the checklist at the end of this file and say in the pull request which reference screen you followed.
4. If your screen needs something no rule covers, pick the closest rule, build it, and name the gap in the pull request. A change to a rule itself is a leader decision.

## The rules

### UI-01 Two kinds of header

| Screen | Header |
| --- | --- |
| **Main tab**: a screen that shows the bottom navigation | The indigo header band (`header`) with white text, and the sheet below it (top radius 32, `GcLayout.sheetTopRadius`). The band says who or where: a greeting or a name in `h1`, one line of context, and one status chip |
| **Task screen**: any screen opened from a tab, with a back or close button | No indigo band. A plain bar on the `background` colour, 68 high: a 44 × 44 white back button on the left, a small title or the step count in the middle, at most one action on the right |

- On a task screen the headline goes in the page, in `h1`, under the bar. It may wrap to two lines.
- A tool screen (a chat, an edit form) puts its name in the bar in `title` size and has no headline.
- Use the close icon on the first step of a flow and on edit forms. Use the back arrow everywhere else.
- Indigo therefore means one of two things: this is a main tab (the band), or this is the button to press (`action`). Links use the darker `link` indigo.
- Bottom navigation: Figma Direction A has a white four-slot bar (student: Home, Gigs, Wallet, Profile; poster: Home, Applicants, Jobs, Profile) with an indigo mark on the active item. The app still shows the Direction G floating pill (Home, Me) until that bar is built.

Reference: `s15` (main tab), `s04` (task screen), `s11` (step in a flow), `s24` (tool screen).

### UI-02 One main button, fixed at the bottom

- A screen with a form or a decision has exactly one primary button (`action`, indigo, white label). It is fixed to the bottom edge and does not scroll away.
- It is disabled (`actionDisabled`) while a required field is empty. What the fields hold is checked when the button is pressed, and each problem is shown under its field, so the user is always told what is wrong.
- Its label says what happens or what comes next: "Next: pay and review", "Retake selfie", "Continue as a job poster". Avoid a bare "Next", "OK" or "Submit".
- A main tab has no fixed button, because the nav is there. An empty main tab may hold one primary button inside its empty-state card.

Reference: `s03`, `s04`, `s13`.

### UI-03 Second and destructive actions

- A second action is a white tertiary button, an outlined secondary button or an indigo text link (`link`), never a second primary button.
- A destructive action ("Cancel job", "Delete draft") is `danger` text on a white button. It is never the primary button and never the widest button on the screen.
- Log out is a plain text button or a row, not a red one. It destroys nothing.

Reference: `s16`, `s07`, `s17`.

### UI-04 Flows with steps

- The bar shows the flow's name and "Step n of N".
- A progress bar with one segment per step sits under the bar.
- The headline is the name of the step ("When and where").
- The button names the next step.

Reference: `s11` to `s14`, `s21`.

### UI-05 A state is a chip with a word

Never show a state with colour alone or with small grey text.

| State | Chip |
| --- | --- |
| Open, live | `indigo/50` fill, `text` label |
| Done, passed, uploaded | `indigo/50` fill, `indigo/700` label, check icon |
| Verified, accepted | `successSoft` fill, `successText` label (the VerifiedBadge and the Accepted status chip) |
| Waiting, in review, pending, coming soon, not verified | `warningSoft` fill, `warningText` label, clock icon |
| Failed, rejected | `dangerSoft` fill, `danger` label, close icon |
| Neutral facts (4 spots) | `background` fill, `textMuted` label |

The values are those of the StateChip, StatusChip and VerifiedBadge components in the Direction A Figma file, read on 5 Dec 2026.

Reference: `s06`, `s22`, `s15`.

### UI-06 Empty and zero states

- An empty screen says what to do first and offers one action.
- Do not show tiles of zeros or dashes. If a figure cannot exist yet, say in one line when it will ("Your rating appears after your first finished job").
- A list that is empty because of an earlier step says which step ("Get verified first, then you can browse and apply").

Reference: `s10`, `s17`, `s20`.

### UI-07 Money

- All amounts for one decision sit in one receipt card: line items, a dashed divider, then the total last and in the largest type.
- Each line says what it is and how it was worked out ("RM16.00 × 6 hours").
- On a detail page the total goes in the ink money card, in the `balance` style.
- Say when money is taken ("You pay when you accept a worker").
- Money format and the "Simulated payment (prototype)" caption follow `branding/guidelines.md` section 8.

Reference: `s14`, `s16`.

### UI-08 Form fields

- The label sits above the field. A placeholder is never the only label.
- Date, time, place, email and password fields have a leading icon.
- A unit or prefix sits inside the field: "RM", "per hour", "hrs", "+60".
- An optional field says "Optional" at the right of its label.
- A hint is one line under the field. A limit is always visible: a character count under a text box, at the right, "Up to 10 per job" under a counter.
- An error under a field goes as soon as the user changes that field.
- A value that is worked out for the user is shown, not left for them to work out ("6-hour shift").
- A chosen place, file or person becomes a card with a "Change" link. Do not leave it cut off inside a text field.

Reference: `s03`, `s12`, `s13`, `s14`.

### UI-09 Anything that can be tapped looks like it

- A row that opens another screen ends with a chevron.
- A row that needs something from the user has a button on it ("Add").
- A row that can be changed has a "Change" or "Edit" link.
- A row with none of these is read-only.

Reference: `s04`, `s05`, `s17`.

### UI-10 Choosing one of a few options

- Two to four options are cards, not a toggle or radio list.
- The selected card has a 2 px `text` outline and an indigo selected control (`action`: the radio ring and dot, or a tick). An unselected card has a 1 px `textMuted` outline. Links and information also use indigo; a selection is told apart by the outline.
- An option that is not available yet stays visible with a "Coming soon" chip and cannot be selected.
- If each option needs something from the user, the card says so ("You will need: MyKad or passport").

Reference: `s02`, `s11`.

### UI-11 Group related things

- Related rows share one white card with dividers. Do not give each row its own card.
- Required items come before optional ones, each under its own label, with a count for the required ones ("0 of 2 added").
- A long list of chips is grouped under short headings, with the chosen chips first.

Reference: `s04`, `s17`, `s26`.

### UI-12 Explanations

- At most one information card (`indigo/50` fill) on a screen.
- A reassurance or a short explanation is one muted line under the headline.
- A consent sits directly above the button it belongs to.

Reference: `s04`, `s14`.

### UI-13 Result and status screens

- The headline says the state in a few words: "You're verified", "In review", "We couldn't verify your identity".
- List what passed and what failed, each with a chip (UI-05).
- After a failure, say how to do better, and put the tries left under the button.
- For a wait, the step in progress says who is acting and how long they have.
- The main button is the next useful step.

Reference: `s06`, `s07`, `s22`.

### UI-14 Values and widgets

- Use token names only. No hex values, sizes or font names in a screen file.
- The reference HTML was fitted by hand. Where a gap or padding in it is not on the token scale (4, 8, 12, 16, 24, 32, 48, 64), use the nearest token.
- The sizes in "Sizes the reference adds" below are the only ones allowed outside the kit.

### UI-15 Words

- Sentence case. Short and plain. Say what happens next.
- A button is a verb phrase.
- Use the same word for the same thing on every screen (job, spot, worker, poster, verified).
- New wording that states a fact about the service (a time limit, a fee, what happens to data) needs a source in the register or the minutes. Without one, ask the group leader.

## Sizes the reference adds

These sizes came from the reference screens and were accepted for use (minutes 2026-11-17, D3). They are now in the Direction A Figma kit (the "A1 redesign additions" frame); the values below were read from it on 5 Dec 2026. They are not in `tokens.json`.

| Item | Value | Used for |
| --- | --- | --- |
| Plain bar | 68 high; back button 44 × 44, `surface` fill | Task screens (UI-01) |
| Small button | 40 high, pill, `action` fill, white label | "Add" on an upload row, "Verify" on a warning card |
| Button inside a card | 48 high | "Verify now", "Use this profile" |
| Small icon tile | 44 × 44, radius 12, `action` fill | Rows inside a grouped card |
| Quick-reply chip | 36 high, pill, `text` fill, white label | The AI profile chat |
| Dashed outline | 1.5 px, 4 px dashes, `textMuted` colour | The "Add" chip, an empty slot in a list |
| Selected card | 2 px `text` outline, radius 12 | UI-10 |
| Focused field | 2 px `text` border (error: 2 px `danger`) | The field being typed in |

## Checklist for the pull request

Copy this into the pull request when a screen is added or changed.

- [ ] Header matches UI-01: indigo band only on a main tab; plain bar and a headline in the page on a task screen
- [ ] One primary button; fixed at the bottom on a form or decision screen; its label says what happens (UI-02)
- [ ] Second actions are white or text; destructive actions are red text (UI-03)
- [ ] Every state is a chip with a word (UI-05); no tiles of zeros or dashes (UI-06)
- [ ] Amounts are in one receipt with the total last and largest (UI-07)
- [ ] Fields have labels above, icons, units and visible limits (UI-08)
- [ ] Every row that can be tapped shows a chevron, a button or a link (UI-09)
- [ ] Only token names and widgets from `app/lib/core/widgets/` (UI-14)
- [ ] Named the reference screen followed, and any gap no rule covers
