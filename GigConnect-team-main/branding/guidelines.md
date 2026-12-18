# GigConnect brand guidelines: Direction A "Soft Signal"

Agreed by the group on 4 Dec 2026 as the design direction for the application (`docs/minutes/2026-12-04-design-direction.md`). Direction G "Mint Ink" is retired. Other directions were evaluated and rejected.

Source: Figma file `6ZmbnhZYnTdJxoIqVrg70c` (`design/figma-links.md`), variable collections A Primitives, A Color, A Space and A Radius, and text styles `A/*`, as read on 4 Dec 2026. If Figma and this file disagree, Figma wins: update this file and `tokens.json` in the same pull request. Rules marked **[proposed]** are not defined in Figma and need owner approval. Rules marked **[repo]** are decisions taken when the tokens were mapped into the app, not in Figma.

In code, use the names in `tokens.json`. Never hardcode hex values, sizes or font names.

## 1. Brand

Soft indigo on a warm paper ground, with near-black ink for text. Turmeric is for earnings and warnings. Teal is for verified states. The look is friendly and trustworthy, and it stays calm around money.

- Indigo: action, header bands and links.
- Ink: text and weight.
- Turmeric: earnings and waiting states.
- Teal: verified and success.
- Red: danger only.

## 2. Logo

| Asset | File | Background | Use |
| --- | --- | --- | --- |
| Colour lockup | `logo/gigconnect-lockup-color.svg` | `paper` or `white` | Headers, documents, splash on light |
| Reversed lockup | `logo/gigconnect-lockup-reversed.svg` | `indigo/600` or `ink/900` | Welcome screen and other dark surfaces |
| App icon | `logo/gigconnect-app-icon.svg` | none | App icon source |

- The three files in `branding/logo/` are the Direction A wordmark, reversed wordmark and app icon, exported as SVG from the Figma components `brand/lockup-color`, `brand/lockup-reversed` and `brand/app-icon` on 4 Dec 2026. `tool/gen_tokens.dart` copies the wordmark and icon into the app. The icon file is a full-bleed square, as the stores need it; the app rounds it with `GcRadius.r12`. **Open:** the trademark search and the mascot resemblance check (OI-17, OI-18).
- The wordmark is converted to outlines; do not retype it in a font.
- Clear space and minimum size are not defined in Figma. **[proposed]** Clear space equal to about 0.35 × the tile height; minimum lockup width 96 px on screen.
- App stores need square, full-bleed icons. Export a store version from Figma. Store requirements **[VERIFY]** against the current store guidelines.

## 3. Colour

### 3.1 Palette

Values from the A Primitives collection. The Dart names are the generated ones in `tokens.g.dart`.

| Token | Hex | Used for |
| --- | --- | --- |
| `ink/900` | `#1A1840` | Primary text, money card, selected chip, nav |
| `ink/800` | `#24215A` | Raised surface on ink |
| `ink/700` | `#3A3866` | Dividers on dark surfaces |
| `ink/500` | `#5A577F` | Muted text, placeholder, unchecked border **[repo]** |
| `indigo/50` | `#EEEDFD` | Surface muted, icon button fill on white |
| `indigo/100` | `#DEDCFB` | Tints |
| `indigo/200` | `#BDB8F6` | Disabled primary button |
| `indigo/400` | `#7B72EE` | Decorative only |
| `indigo/600` | `#4A3FE0` | Brand colour: header band, primary button, focus ring |
| `indigo/700` | `#3A30B8` | Pressed primary, links |
| `turmeric/100` | `#FFF1CC` | Pending and in-review chips |
| `turmeric/300` | `#FFD36B` | Dark-mode warning text (no dark palette yet) |
| `turmeric/500` | `#FFB41F` | Earnings accent, selection indicators **[proposed]** |
| `turmeric/700` | `#8A5A00` | Text on turmeric tints |
| `teal/100` | `#D4F1F8` | Verified badge, soft success surface |
| `teal/500` | `#2AA5D0` | Verified fill (icons, not text) |
| `teal/700` | `#07688A` | Text on teal tints |
| `danger/100` | `#FDE4E6` | Error and safety card background |
| `danger/600` | `#B52639` | Errors, destructive actions, safety |
| `sand/200` | `#E4DDCF` | Borders on light surfaces (Figma `border`) |
| `sand/400` | `#B9B1A0` | Not used for text or for non-text borders: 2.13:1 on white |
| `paper` | `#FBF8F2` | App background (the ground) |
| `white` | `#FFFFFF` | Cards, inputs, tertiary button |
| `cream` | `#FFEFD6` | Not used in MVP screens |

### 3.2 Semantic names

Use these names in code, not palette names.

| Semantic | Token |
| --- | --- |
| `background` | `paper` |
| `header` | `indigo/600` |
| `surface` | `white` |
| `surfaceInverse` | `ink/900` |
| `text` | `ink/900` |
| `textMuted` | `ink/500` |
| `textOnInverse` | `white` |
| `placeholder` | `ink/500` **[repo]** (Figma has no placeholder token) |
| `action` / `actionPressed` / `actionDisabled` | `indigo/600` / `indigo/700` / `indigo/200` |
| `link` | `indigo/700` |
| `danger` / `dangerSoft` | `danger/600` / `danger/100` |
| `infoSoft` | `teal/100` **[repo]** (Figma has no blue) |
| `warningSoft` / `warningText` | `turmeric/100` / `turmeric/700` |
| `successSoft` / `successText` | `teal/100` / `teal/700` |

### 3.3 Colour pairs and contrast

WCAG 2.x contrast ratios computed from the hex values above on 4 Dec 2026. Thresholds: text 4.5:1 (WCAG 1.4.3); non-text 3:1 (WCAG 1.4.11); disabled exempt; decorative no requirement. This is a calculation of the listed pairs, not a WCAG audit of every screen.

| Foreground | Background | Use | Kind | Ratio | Result |
| --- | --- | --- | --- | --- | --- |
| `ink/900` | `paper` | Body text on the sheet | Text | 15.87 | Pass AA |
| `ink/500` | `paper` | Muted text on the sheet | Text | 6.38 | Pass AA |
| `ink/900` | `white` | Text on cards and inputs | Text | 16.82 | Pass AA |
| `ink/500` | `white` | Field labels, placeholder, muted text on cards | Text | 6.76 | Pass AA |
| `white` | `indigo/600` | Header title, primary button label | Text | 6.82 | Pass AA |
| `white` | `indigo/700` | Primary button label, pressed | Text | 9.15 | Pass AA |
| `paper` | `ink/900` | Text on dark surfaces (money card, selected chip, Open chip) | Text | 15.87 | Pass AA |
| `indigo/700` | `paper` | Links on the sheet | Text | 8.63 | Pass AA |
| `indigo/700` | `white` | Links on cards | Text | 9.15 | Pass AA |
| `danger/600` | `paper` | Error text on the sheet | Text | 6.00 | Pass AA |
| `danger/600` | `white` | Error text on cards and inputs | Text | 6.36 | Pass AA |
| `danger/600` | `danger/100` | Safety card, danger message | Text | 5.28 | Pass AA |
| `turmeric/700` | `turmeric/100` | Pending, accepted and in-review chips | Text | 5.28 | Pass AA |
| `teal/700` | `teal/100` | Verified badge, success tint | Text | 5.28 | Pass AA |
| `ink/900` | `teal/100` | Text in info cards | Text | 14.21 | Pass AA |
| `ink/500` | `indigo/50` | Muted text on surface-muted | Text | 5.85 | Pass AA |
| `ink/900` | `indigo/200` | Primary button label, disabled | Disabled | 9.09 | Exempt |
| `indigo/600` | `white` | Toggle on; checked checkbox on a card | Non-text | 6.82 | Pass 3:1 |
| `indigo/600` | `paper` | Toggle on; checked checkbox on the sheet | Non-text | 6.44 | Pass 3:1 |
| `ink/500` | `white` | Unchecked checkbox border on a card | Non-text | 6.76 | Pass 3:1 |
| `white` | `indigo/600` | IconButton glyph on the header band | Non-text | 6.82 | Pass 3:1 |
| `sand/400` | `white` | Not used: unchecked border | Non-text | 2.13 | **Fail 3:1 (not used)** |
| `white` | `paper` | White cards on the sheet | Decorative | 1.06 | No requirement |

### 3.4 Known contrast issues

None in the pairs above. The Direction G failures (mint text, placeholder on white, toggle and checkbox borders, IconButton on mint) do not apply to Direction A. Re-run the calculation for any new pair before use. The following remain open:

1. **Checkbox border in unchecked state** must use `ink/500`, not `sand/400`.
2. **Border token** (`sand/200`, Figma `border`) is a low-contrast edge on white and is not a non-text indicator. An input must not rely on its edge alone: use the 2 px `ink/500` edge for focused or required inputs. **[proposed]** The ratio for `sand/200` on white is not yet calculated.
3. **Turmeric** is for earnings and warnings. Use it as text only on `turmeric/100` (`turmeric/700`, 5.28:1), never on white or paper.

### 3.5 Colour rules

- Status is never shown by colour alone. Pair it with a word or an icon (Open, Accepted, Pending review, Verified).
- Red is for errors, the safety card and destructive actions only.
- Indigo is the action colour and the header colour. Do not use `indigo/600` as the only text colour for a status.
- One primary button per screen.
- No gradients. Shadows use `shadow/md` and `shadow/sm` from Figma (section 6).
- Dark mode is not designed. The A Color collection has a Dark column of variable values, but no screen has been checked in it. Do not ship a dark-mode toggle until a dark palette passes a contrast check. **[proposed]**

## 4. Typography

Two families. Fredoka is for display text, headings and numbers. Plus Jakarta Sans is for everything else. Font files are not stored in this repository; google_fonts loads them at runtime.

| Style | Family | Weight | Size / line height | Use |
| --- | --- | --- | --- | --- |
| `balance` | Fredoka | Bold 700 | 32 / 40 | Wallet and held balances (Figma `A/display`) |
| `h1` | Fredoka | SemiBold 600 | 28 / 36 | Screen title (Figma `A/h1`) |
| `h2` | Fredoka | SemiBold 600 | 22 / 28 | Section title (Figma `A/h2`) |
| `title` | Plus Jakarta Sans | Bold 700 | 18 / 24 | Card title (Figma `A/title`) |
| `price` | Fredoka | Bold 700 | 24 / 32 | Pay amounts and figures (Figma `A/number`) |
| `body` | Plus Jakarta Sans | Regular 400 | 16 / 24 | Default text, input value (Figma `A/body`) |
| `bodySm` | Plus Jakarta Sans | Medium 500 | 14 / 20 | Secondary text, descriptions (Figma `A/body-sm`) |
| `label` | Plus Jakarta Sans | Medium 500 | 14 / 20 | Field labels, chips. **[repo]** Figma has no 13 px style; the Direction G 13 px label is raised to 14 px |
| `caption` | Plus Jakarta Sans | SemiBold 600 | 12 / 16 | Status chips, "Simulated payment (prototype)" (Figma `A/caption`) |
| `button` | Plus Jakarta Sans | Bold 700 | 16 / 24 | All buttons (Figma `A/button`) |

- Sentence case everywhere: no all caps, and no title case in labels.
- Minimum on-screen text is 14 px; 12 px is for captions only.
- Support the operating system's font scaling. Any container that holds text must grow, not clip.
- The `balance` and `price` sizes are the Figma values. The Direction G sizes (38 and 18) are retired.

## 5. Spacing, radius and layout

| Group | Values (Figma) |
| --- | --- |
| Space | 4, 8, 12, 16, 24, 32, 48, 64 |
| Radius | 8, 12, 20, 28, 32, 999 (pill) |

- **[repo]** The app uses `s24` where Direction G used `s20` (icon sizes and gaps; 20 is not in the scale). Radius mapping: 16 → 12 (inputs, checkboxes), 18 → 20 (icon tiles), 24 → 20 (cards and list rows), 28 kept (money card), 48 → 32 (sheet top corners). Review these against the Figma frames.
- The design frame is 390 × 844.
- Page inset is 24, and button and input height is 56 (layout values carried from Direction G; not in the A pack; **[proposed]** for review).
- Do not invent other spacing or radius values.

## 6. Screen anatomy

1. **Status bar:** system, light tone on indigo bands, dark on paper.
2. **Header band:** `indigo/600`, about 124 px tall, with the title in `h1` and an optional back button. Hero screens (Home, Wallet, Profile, poster home, applicant profile, gig detail) keep the band, per the Figma BalanceCard and HeroCard spec. Other screens use a plain bar on `paper`. Figma is the reference.
3. **Sheet:** `paper`, starting at y = 124, with top corners radius 32 **[repo]** (Figma `radius-panel`). Content has a 24 px side inset.
4. **Cards:** `white`, radius 20, padding 16, gap 12. Shadow `shadow/sm`.
5. **Money card:** `ink/900`, radius 28, text `white` in the `balance` style.
6. **Bottom navigation:** a white 4-slot bar in Figma (student: Home, Gigs, Wallet, Profile; poster: Home, Applicants, Jobs, Profile). The active item uses an `indigo/600` icon and label. Shadow `shadow/md`. The Direction G floating pill is retired; `FloatingNav` is not used by any Direction A screen.
7. **Content under the nav:** keep 100 px of bottom padding so the last item can clear the bar.

## 7. Components

Component names in code should match the Figma names.

| Component | Spec |
| --- | --- |
| Button | 56 high, pill. **Primary:** `indigo/600` fill, `white` label; `indigo/700` when pressed; `indigo/200` when disabled. **Secondary:** transparent, 2 px `ink/900` border, `ink/900` label. **Tertiary:** `white` fill, `ink/900` label; `indigo/50` when pressed (Figma Button frame, checked 4 Dec 2026). **Link:** no fill, `indigo/700` label. Small (40 high) and in-card (48 high) variants exist in Figma |
| IconButton | 44 × 44 circle. On paper: `white` fill with `ink/900` icon. On the header band: white icon |
| Chip | 40 high, pill. Selected: `ink/900` fill, `white` label. Unselected: 2 px `ink/500` border, `ink/900` label |
| StatusChip | 28 high, pill. Open: `indigo/50` fill, `ink/900` label. Accepted: `teal/100` fill, `teal/700` label. Pending review and In review: `turmeric/100` fill, `turmeric/700` label. Always keep the word |
| VerifiedBadge | 28 high, pill, `teal/100` fill, `teal/700` text, check icon with gap 4. Variants: Verified, SSM verified |
| IconTile | 52 × 52, radius 20 |
| GigCard | 342 × 152, `white`, radius 20, padding 16, gap 12 |
| ListRow | 342 × 76, `white`, radius 20, padding 16 / 12, gap 16 |
| InfoCard | radius 20. Info: `teal/100` with `ink/900` text. Safety: `danger/100` with `danger/600` text |
| FormField | Height 56. Label in `label` style, `ink/500`. Value in `body` style, `ink/900`. Placeholder `ink/500`. Field fill `white`. Error adds a `danger/600` message line |
| Toggle | 48 × 28. On: `indigo/600`. Off: `ink/500`. White thumb |
| Checkbox | 24 × 24, radius 8. Checked: `indigo/600`. Unchecked: `white` with a 2 px `ink/500` border. Give it a 44 × 44 hit area in code |
| Cil mascot | Six poses in Figma (`hello`, `verified`, `caution`, `paid`, `ontheway`, `sleep`). One per screen, at least 96 px tall. Not on admin screens, failure, rejection or dispute screens |

`design/ui-rules.md` lists sizes used in the approved redesign that are not in the Figma kit yet. Those still apply until Figma is updated.

## 8. Content rules

- Plain, short and direct. Say what happens next.
- Sentence case. **[proposed]** No exclamation marks except in the successful end state of a flow.
- Money: `RM` followed by the amount with no space, and two decimals in money flows (for example `RM96.00`). Some current screens print `RM 105.60` or `RM96 held`; follow the rule in code.
- Every money screen carries the caption "Simulated payment (prototype)" until real payments exist (register §1: no real money in the prototype).
- Credited money uses `teal/700` with a "+" sign. Figma marks this as "proposed" in the brand pack; owner approval is still needed. **[proposed]**
- How the platform fee is shown depends on D-01 (`docs/decisions-pending.md`), which is closed for the rule but not for the gateway fee.

## 9. Accessibility

- Touch targets are at least 44 × 44. The 24 px checkbox and radio need a 44 px hit area in code.
- Text contrast follows section 3.3.
- Never rely on colour alone for status, errors or selection.
- Support Dynamic Type and Android font scale. No fixed-height text containers.
- Give icon-only buttons an `accessibilityLabel` (back, close, report, scan).
- Respect reduced motion. Motion is not specified in Figma. **[proposed]** Keep transitions to a 200 ms dissolve or slide.

## 10. Open items

1. **Logo files** in `branding/logo/` are the Direction A files (section 2). The trademark search (OI-17) is still open.
2. **Brand pack checks** from the Direction A pack: trademark search for "GigConnect" at MyIPO **[VERIFY-MY]**; Cil resemblance check against commercial mascots **[VERIFY]**; font licences for Fredoka and Plus Jakarta Sans **[VERIFY]** that the licence permits app use and the repository's risk table is updated.
3. **Admin screens** use Direction A tokens with no Cil. This is an extrapolation; the pack has no admin specification. Owner confirmation needed.
4. **Dark mode:** no palette. The Figma Dark column of A Color is not reviewed for contrast.
5. **Logo clear space, minimum size and motion** are **[proposed]**.
6. **Icons:** not in this folder yet.
7. **Shadows:** `shadow/md` and `shadow/sm` are defined in Figma. The app does not use them yet; `tokens.json` records them for reference only.
8. **Layout values** (page inset, control height, nav size) are carried over from Direction G because the A pack does not define them.
