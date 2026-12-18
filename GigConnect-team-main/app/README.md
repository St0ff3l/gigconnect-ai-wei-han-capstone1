# GigConnect app

Flutter for iOS, Android and web (ADR-13), with Bloc and GoRouter (ADR-15). Setup and commands: the "Development setup" section of the root `README.md`.

- `lib/core/theme/tokens.g.dart` is generated from `branding/tokens.json` by `tool/gen_tokens.dart`; do not edit it by hand. The same tool copies the logo SVGs into `assets/brand/`.
- Fredoka and Plus Jakarta Sans load through `google_fonts`; font files are not stored in the repository (`branding/guidelines.md` §4).
- `lib/features/<feature>/` holds screens and their cubits; `lib/core/` holds the theme, router and shared widgets.
- `lib/api/generated/` is the API client, generated from `../api/openapi.json` by `dart run swagger_parser` (plain Dart, no build step). Do not edit it by hand.
- `lib/core/auth/` holds the session: `AuthRepository` (the only code that calls the auth API), the token store (secure storage on mobile, an httpOnly cookie on web) and `SessionCubit`, which the router follows.
- Screens built so far: 01 Welcome, 02 Account type, 02a Help sheet, 03 Student sign-up, 18 Poster sign-up, 30/30b Log in, plus Confirm email and Reset password (not in Figma; built from the brand). Home screens are placeholders.
- `test/integration/` runs the real client against a running API: `GC_API_IT=1 flutter test test/integration`.
