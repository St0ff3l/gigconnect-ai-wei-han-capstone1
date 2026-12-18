# Minutes: browsing jobs (FR-08, FR-09)

- Date and time: 20 Nov 2026
- Place / platform: decisions given to Claude Code before building
- Chair: Ahmad Ali A Algarni (group leader)
- Minute-taker: Ahmad Ali A Algarni
- Present: Ahmad Ali A Algarni
- Absent (with or without apology): Abdullah Alata, Ai Wei Han, Mazihang, Justin Valentino

These are leader decisions. The leader asked for the features from FR-08 on to be started, in register order. Browsing jobs comes first, and `docs/handover.md` section 8 listed seven points to decide before building it. Four were put to the leader and decided. Three were not put to him yet and stay open (below). No code was written in this sitting.

## Agenda

1. Who can browse.
2. What a student sees of the job's place before being accepted.
3. How the app knows where the student is.
4. The map.

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | Any signed-in student can see the job list and a job's detail. Applying stays locked until the student is verified. A signed-out visitor sees no jobs. The student home keeps the "Get ready to apply" checklist above the list, and the line on reference `s20` becomes "Get verified first, then you can apply" | FR-08, FR-09, BR-01, screen 31, reference `s20` | Group leader |
| D2 | Before a poster accepts them, a student sees the job's area (for example "Subang Jaya"), the distance and an approximate map point. The API never sends a student the exact coordinates or the full address. The full address is shown after acceptance, which is built with FR-12. `jobs` gets a column for the area, filled from the address search | FR-08, FR-09, FR-12, screen 08 | Group leader |
| D3 | The student's position comes from the phone's location, asked for with a permission prompt through the `geolocator` package (a new dependency). If the student refuses, or the browser has no location, the student searches for an area with the address search already built | FR-08, screen 32 | Group leader |
| D4 | The first pull request holds the API search, the list, the filters and the job detail. The map screen comes in the next pull request, built with the `flutter_map` package (a new dependency) and OpenStreetMap tiles | FR-08, screen 07, D10 (16 Nov) | Group leader |

## Decisions of 10 Dec 2026

The five open points of 20 Nov 2026, and three points about how to build, were put to the leader by Claude Code on 10 Dec 2026 before any browse code was written; D13 to D19 were put to him the same day, after the Figma frames were read, and answered "as recommended". These are leader decisions.

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D5 | Until Ai Wei Han's matching rule exists, the list is sorted by distance, then start time. No "Top matches" label is shown. The order is worked out in one function that Ai Wei Han can replace | FR-08, ADR-10, pending-decisions minutes D6 | Group leader |
| D6 | The "Verified posters only" toggle on the filter sheet becomes "SSM verified only": it shows only jobs whose poster has an approved SSM check | FR-08, BR-02, screen 32 | Group leader |
| D7 | Student screens say "job", as poster screens do (UI-15). The register glossary (§4) is to change "gig" to "job" for the student side | FR-08, FR-09, register §4, UI-15 | Group leader |
| D8 | The list shows OPEN jobs only, and only until their start time | FR-08, register §5 (Job) | Group leader |
| D9 | The filter sheet gets a date filter: "Any day", "Today", "This week" and "Pick a date" | FR-08, screen 32 | Group leader |
| D10 | The browse work does not wait for PRs #51, #62 or the other open pull requests that do not touch it. It waits for #70 (Direction A colours in the shared widgets) and #73 (UI rules for Direction A) before the screens are built | PRs #51, #62, #70, #73 | Group leader |
| D11 | The browse screens take their layout from the Figma exports `06-home`, `07-map-browse`, `08-gig-detail` and `32-filter-sheet` and from references `s20` and `s16`, and their colours and components from the Direction A Figma file. Each gap is named in the pull request | `design/ui-rules.md`, `design/ui-reference/` | Group leader |
| D12 | The app takes only the colours from the Direction A Figma file, and only its light mode. The app has no dark theme. The Figma variables read on 10 Dec 2026 (design-system page) are the same values as `branding/tokens.json` on `main` | D11, `branding/tokens.json` | Group leader |
| D13 | Each job has one approximate point, 200 to 500 m from the exact place in a random direction, set when the place is set. The map point, the distance and the radius filter all use it, and distances are shown to 0.1 km, so a student cannot find the place by measuring from several spots. The exact place is used only after acceptance | FR-08, FR-09, D2 | Group leader |
| D14 | The line under a job's title shows the business name and the area for a business poster ("Kopi Corner · SS15, Subang Jaya"), and the area only for an individual poster. No private person is named before acceptance | FR-08, FR-09, D2, screens 06 and 08 | Group leader |
| D15 | The student home has a search box that searches job titles | FR-08, screen 06 | Group leader |
| D16 | Filter values: distance 1, 3, 5, 10 or 25 km, 10 km by default; pay "Any", "RM12+" or "RM15+"; the four post-a-job categories (D12 of 16 Nov 2026). No job-type filter until long-term jobs exist (FR-22) | FR-08, screen 32 | Group leader |
| D17 | The job detail has no bookmark and no "You meet all N". The report button comes with FR-19. Requirements are listed as the poster wrote them | FR-09, FR-19, screen 08 | Group leader |
| D18 | The safety banner on the job detail says: "Never pay to apply. If a poster asks for a deposit, don't pay it. The exact address is shown after you're accepted." | FR-09, screen 08 | Group leader |
| D19 | The student home shows no "Earned this month" card until the wallet exists (FR-17, UI-06) and no quick chips; the filter button opens the filter sheet | FR-08, FR-17, screen 06 | Group leader |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Change the line on reference `s20` to "Get verified first, then you can apply" (D1), in the pull request that builds the student home | Whoever builds that screen | With that pull request | Open |
| A2 | Put the open points to the leader before the list is built | Whoever builds browsing | Before the first browse pull request | Done 10 Dec 2026 (D5 to D9) |
| A3 | Read OpenStreetMap's tile usage policy before the map pull request and show the credit it asks for (D4). Its tile servers are for light use only | Whoever builds the map | With the map pull request | Open |
| A4 | Change the register glossary (§4) so the student side says "job" (D7) | Abdullah Alata (register owner) | Before the browse pull request merges | Open |

## Open questions carried forward

None for browsing. The five points listed here on 20 Nov 2026 were decided on 10 Dec 2026 (D5 to D9).

## Next meeting

- Date: TBC
- Agenda items: none for browsing
