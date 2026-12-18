import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

enum GcButtonVariant { primary, secondary, tertiary, destructive }

/// Button from branding/guidelines.md §7: 56 high, pill, full width. One primary per
/// screen; a destructive action is red text on white (design/ui-rules.md, UI-02, UI-03).
class GcButton extends StatelessWidget {
  const GcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GcButtonVariant.primary,
    this.busy = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final GcButtonVariant variant;

  /// Shows a spinner and ignores taps while a request is running.
  final bool busy;

  /// Shown before the label.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (
      fill,
      pressed,
      disabled,
      labelColour,
      disabledLabel,
      border,
      disabledBorder,
    ) = switch (variant) {
      GcButtonVariant.primary => (
        GcColors.action,
        GcColors.actionPressed,
        GcColors.actionDisabled,
        GcColors.textOnInverse,
        GcColors.textMuted,
        null,
        null,
      ),
      // Outlined, as in the Figma button: no fill, a 2 px ink edge, a faint indigo fill
      // while pressed (branding/guidelines.md §7).
      GcButtonVariant.secondary => (
        Colors.transparent,
        GcPalette.indigo50,
        Colors.transparent,
        GcColors.text,
        GcColors.textMuted,
        GcColors.text,
        GcPalette.sand400,
      ),
      GcButtonVariant.tertiary => (
        GcColors.surface,
        GcPalette.indigo50,
        GcColors.background,
        GcColors.text,
        GcColors.textMuted,
        null,
        null,
      ),
      GcButtonVariant.destructive => (
        GcColors.surface,
        GcColors.surface,
        GcColors.surface,
        GcColors.danger,
        GcColors.textMuted,
        null,
        null,
      ),
    };

    return SizedBox(
      width: double.infinity,
      height: GcLayout.controlHeight,
      child: FilledButton(
        onPressed: busy ? () {} : onPressed,
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(context.text.button),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: GcSpace.s16),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabled;
            if (states.contains(WidgetState.pressed)) return pressed;
            return fill;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? disabledLabel
                : labelColour,
          ),
          side: border == null
              ? null
              : WidgetStateProperty.resolveWith(
                  (states) => BorderSide(
                    color: states.contains(WidgetState.disabled)
                        ? disabledBorder!
                        : border,
                    width: 2,
                  ),
                ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
        child: busy
            ? Semantics(
                label: '$label, loading',
                child: SizedBox.square(
                  dimension: GcSpace.s24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: labelColour,
                  ),
                ),
              )
            : icon == null
            ? Text(label, maxLines: 1, overflow: TextOverflow.fade)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: GcSpace.s24),
                  const SizedBox(width: GcSpace.s8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The small button of design/ui-rules.md ("Sizes the reference adds"): 40 high, ink,
/// as wide as its label. For an action on a row or a card ("Add", "Verify").
class GcSmallButton extends StatelessWidget {
  const GcSmallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: FilledButton(
        onPressed: onPressed,
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(context.text.bodySm),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: GcSpace.s16),
          ),
          backgroundColor: const WidgetStatePropertyAll(
            GcColors.surfaceInverse,
          ),
          foregroundColor: const WidgetStatePropertyAll(GcColors.textOnInverse),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: GcSpace.s16),
              const SizedBox(width: GcSpace.s4),
            ],
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
