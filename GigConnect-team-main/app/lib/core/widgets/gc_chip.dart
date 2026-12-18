import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_dashed.dart';

/// Chip from branding/guidelines.md §7: 40 high, pill. Selected: ink with a white
/// label. Unselected: white with an ink label.
class GcChip extends StatelessWidget {
  const GcChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.showCheck = true,
  });

  final String label;
  final bool selected;

  /// False for a tab, where the dark fill alone marks the selected chip.
  final bool showCheck;

  /// Null makes the chip a plain label (the skills on a profile).
  final VoidCallback? onTap;

  /// Shown before the label. Without one, a selected chip shows a check.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colour = selected ? GcColors.textOnInverse : GcColors.text;
    final leading = icon ?? (selected && showCheck ? Icons.check : null);
    return Semantics(
      button: onTap != null,
      selected: onTap != null ? selected : null,
      child: Material(
        color: selected ? GcColors.surfaceInverse : GcColors.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(
              horizontal: GcSpace.s16,
              vertical: GcSpace.s8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  Icon(leading, size: GcSpace.s16, color: colour),
                  const SizedBox(width: GcSpace.s4),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: context.text.label.copyWith(color: colour),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The chip that adds to a list of chips: a dashed outline with a plus
/// (design/ui-rules.md, "Sizes the reference adds").
class GcAddChip extends StatelessWidget {
  const GcAddChip({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GcDashedBorder(
        radius: GcRadius.full,
        child: Material(
          color: Colors.transparent,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(
                horizontal: GcSpace.s16,
                vertical: GcSpace.s8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add,
                    size: GcSpace.s16,
                    color: GcColors.textMuted,
                  ),
                  const SizedBox(width: GcSpace.s4),
                  Text(
                    label,
                    style: context.text.label.copyWith(
                      color: GcColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
