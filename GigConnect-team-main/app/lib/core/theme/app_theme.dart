import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.g.dart';

/// The ten text styles of branding/guidelines.md §4, with the font applied.
@immutable
class GcTextTheme extends ThemeExtension<GcTextTheme> {
  const GcTextTheme({
    required this.balance,
    required this.h1,
    required this.h2,
    required this.title,
    required this.price,
    required this.body,
    required this.bodySm,
    required this.label,
    required this.caption,
    required this.button,
  });

  final TextStyle balance,
      h1,
      h2,
      title,
      price,
      body,
      bodySm,
      label,
      caption,
      button;

  @override
  GcTextTheme copyWith() => this;

  @override
  GcTextTheme lerp(GcTextTheme? other, double t) => this;
}

abstract final class AppTheme {
  /// Light theme only: the brand has no dark palette yet (guidelines §3).
  /// Pass [useGoogleFonts] false in tests, which have no network to fetch the fonts.
  static ThemeData light({bool useGoogleFonts = true}) {
    TextStyle font(TextStyle style) {
      final coloured = style.copyWith(color: GcColors.text);
      return useGoogleFonts
          ? GoogleFonts.getFont(style.fontFamily!, textStyle: coloured)
          : coloured;
    }

    final text = GcTextTheme(
      balance: font(GcType.balance),
      h1: font(GcType.h1),
      h2: font(GcType.h2),
      title: font(GcType.title),
      price: font(GcType.price),
      body: font(GcType.body),
      bodySm: font(GcType.bodySm),
      label: font(GcType.label),
      caption: font(GcType.caption),
      button: font(GcType.button),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: GcColors.background,
      colorScheme: const ColorScheme.light(
        primary: GcColors.action,
        onPrimary: GcColors.textOnInverse,
        secondary: GcColors.surfaceInverse,
        onSecondary: GcColors.textOnInverse,
        surface: GcColors.surface,
        onSurface: GcColors.text,
        error: GcColors.danger,
      ),
      textTheme: TextTheme(
        headlineLarge: text.h1,
        headlineMedium: text.h2,
        titleLarge: text.title,
        bodyLarge: text.body,
        bodyMedium: text.bodySm,
        labelLarge: text.button,
        labelMedium: text.label,
        labelSmall: text.caption,
      ),
      // Dialog and picker buttons ("Cancel", "OK"): ink, because mint on white is too faint
      // to read (branding/guidelines.md §3.3).
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: GcColors.text,
          textStyle: text.button,
        ),
      ),
      extensions: [text],
    );
  }
}

extension GcThemeContext on BuildContext {
  GcTextTheme get text => Theme.of(this).extension<GcTextTheme>()!;
}
