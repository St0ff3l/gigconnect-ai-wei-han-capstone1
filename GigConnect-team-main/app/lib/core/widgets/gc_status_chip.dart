import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

enum GcStatusTone { waiting, good, done, bad, open, quiet, neutral }

/// StatusChip and VerifiedBadge (branding/guidelines.md §7): a small pill that always
/// carries the word, so status never relies on colour alone (§9). The tones are the ones
/// of design/ui-rules.md, UI-05.
class GcStatusChip extends StatelessWidget {
  const GcStatusChip({
    super.key,
    required this.label,
    this.tone = GcStatusTone.waiting,
    this.icon,
    this.showIcon = true,
  });

  final String label;
  final GcStatusTone tone;

  /// Replaces the tone's own icon (a check for good, a cross for bad).
  final IconData? icon;

  /// False where something beside the chip already shows the icon (a step's circle).
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final (fill, text) = switch (tone) {
      GcStatusTone.waiting => (GcColors.warningSoft, GcColors.warningText),
      GcStatusTone.good => (GcColors.successSoft, GcColors.successText),
      // UI-05 (Direction A): done, passed, uploaded.
      GcStatusTone.done => (GcPalette.indigo50, GcPalette.indigo700),
      GcStatusTone.bad => (GcColors.dangerSoft, GcColors.danger),
      // "Open" is the ink chip of screen 20; "quiet" is for ended states.
      GcStatusTone.open => (GcColors.surfaceInverse, GcColors.textOnInverse),
      GcStatusTone.quiet => (GcColors.successSoft, GcColors.textMuted),
      // A plain fact on a white card ("4 spots").
      GcStatusTone.neutral => (GcColors.background, GcColors.textMuted),
    };
    final shown = !showIcon
        ? null
        : icon ??
              switch (tone) {
                GcStatusTone.good || GcStatusTone.done => Icons.check,
                GcStatusTone.bad => Icons.close,
                _ => null,
              };
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(
        horizontal: GcSpace.s12,
        vertical: GcSpace.s4,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(GcRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shown != null) ...[
            Icon(shown, size: GcSpace.s16, color: text),
            const SizedBox(width: GcSpace.s4),
          ],
          Flexible(
            child: Text(
              label,
              style: context.text.caption.copyWith(color: text),
            ),
          ),
        ],
      ),
    );
  }
}
