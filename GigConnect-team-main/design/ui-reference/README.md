# UI reference screens

The 23 screens of the redesign approved on 17 Nov 2026. They are the worked examples for `design/ui-rules.md`: build a new screen to look like the closest one here.

| File | What it is |
| --- | --- |
| `screens.html` | All 23 screens in one page, as HTML and CSS. The source of truth. Each screen is a 390 × 844 frame with an id (`s01` to `s26`) |
| `screens/*.png` | The same screens as pictures, 780 × 1688 |
| `render.sh` | Makes the PNGs from `screens.html` with headless Chrome |

Open `screens.html` in a browser to see every screen, or add an id to see one alone, for example `screens.html#s14`. The page loads Poppins and the Material Symbols icons from Google Fonts, so it needs a network connection. It shows the Direction G screens, which were retired on 4 Dec 2026; the current design is the Direction A Figma file in `design/figma-links.md`.

After changing `screens.html`, run `sh design/ui-reference/render.sh` and commit the PNGs in the same pull request.

## What the reference is and is not

- These are mock-ups, not Flutter code. They show layout, order and wording. They were not tested with users, with large text sizes or on small phones.
- Colours, type sizes and radii are values from `branding/tokens.json`. Some gaps were fitted by hand; rule UI-14 says to use the nearest token.
- Names, emails and jobs in them are made up.
- Only part of the built app looks like this so far. Post a job (`s10` to `s16`) and verification (`s04` to `s07`, `s21` to `s23`) are rebuilt; the other screens built before 17 Nov 2026 still use the old layout (`docs/handover.md`).

## The screens

| Id | Picture | Screen | Rules it shows best |
| --- | --- | --- | --- |
| `s01` | `01-welcome.png` | Welcome | Show the product before sign-up |
| `s02` | `02-account-type.png` | Account type | UI-10 |
| `s03` | `03-sign-up-poster.png` | Poster sign-up | UI-02, UI-08 |
| `s04` | `04-verify-identity.png` | Verify your identity, nothing added | UI-01, UI-09, UI-11, UI-12 |
| `s05` | `05-verify-uploaded.png` | Verify your identity, photos added | UI-05, UI-09 |
| `s06` | `06-verification-result.png` | Verification result, failed | UI-13 |
| `s07` | `07-verified.png` | Verified | UI-13, UI-03 |
| `s10` | `10-poster-home-empty.png` | Poster home, no jobs | UI-06 |
| `s11` | `11-post-job-basics.png` | Post a job, step 1 | UI-04, UI-10 |
| `s12` | `12-post-job-search.png` | Post a job, step 2, address search | UI-08 |
| `s13` | `13-post-job-when-where.png` | Post a job, step 2, filled in | UI-08 |
| `s14` | `14-post-job-pay.png` | Post a job, step 3 | UI-07 |
| `s15` | `15-poster-home.png` | Poster home with a job | UI-01 (main tab), UI-05 |
| `s16` | `16-job-page.png` | Job page | UI-07, UI-03 |
| `s17` | `17-poster-profile.png` | Poster profile (Me tab) | UI-06, UI-11 |
| `s19` | `19-log-in.png` | Log in | UI-02, UI-03 |
| `s20` | `20-student-home.png` | Student home, before browsing exists | UI-06 |
| `s21` | `21-verify-student.png` | Verify your student status | UI-04 |
| `s22` | `22-international-status.png` | International student status | UI-13 |
| `s23` | `23-international-office.png` | International office page | UI-13, UI-03 |
| `s24` | `24-ai-chat.png` | AI profile chat | UI-01 (tool screen) |
| `s25` | `25-student-profile.png` | Student profile (Me tab) | UI-01 (main tab), UI-06 |
| `s26` | `26-edit-profile.png` | Edit profile | UI-11 |

The numbers follow the screenshots of the built app taken on 17 Nov 2026, which is why some are missing.

## Where the ideas came from

Each layout follows a pattern seen in several published apps, looked up on Mobbin on 17 Nov 2026. No screen was copied. The before and after page, with a link to each example, is a private page of the group leader's: https://claude.ai/artifact/E9VJvtfDoVU1hUwiEqB23B
