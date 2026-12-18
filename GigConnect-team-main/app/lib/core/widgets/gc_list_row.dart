import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// ListRow from branding/guidelines.md §7: a white card with an icon tile, a title, a
/// subtitle and a chevron. A row that opens nothing has no chevron (design/ui-rules.md,
/// UI-09).
class GcListRow extends StatelessWidget {
  const GcListRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
    this.chip,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Null for a row that only shows a state.
  final VoidCallback? onTap;

  /// The row's state (UI-05), under the subtitle.
  final Widget? chip;

  /// The red tile of "Log out".
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      child: Material(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GcRadius.r20),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GcSpace.s16,
              vertical: GcSpace.s12,
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: danger ? GcColors.dangerSoft : GcColors.infoSoft,
                    borderRadius: BorderRadius.circular(GcRadius.r20),
                  ),
                  child: Icon(
                    icon,
                    color: danger ? GcColors.danger : GcColors.link,
                  ),
                ),
                const SizedBox(width: GcSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.title),
                      Text(
                        subtitle,
                        style: context.text.bodySm.copyWith(
                          color: GcColors.textMuted,
                        ),
                      ),
                      if (chip != null) ...[
                        const SizedBox(height: GcSpace.s8),
                        chip!,
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: GcSpace.s8),
                if (onTap != null)
                  const Icon(Icons.chevron_right, color: GcColors.text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
