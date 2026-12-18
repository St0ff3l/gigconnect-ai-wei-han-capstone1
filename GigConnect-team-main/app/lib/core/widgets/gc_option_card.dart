import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_status_chip.dart';

/// One of a few options to choose from (design/ui-rules.md, UI-10). The selected card
/// has a 2 px ink outline and a mint tick. An option that is not available yet stays
/// visible with a chip and cannot be chosen.
class GcOptionCard extends StatelessWidget {
  const GcOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.selected = false,
    this.onTap,
    this.unavailable,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  /// Why it cannot be chosen yet, e.g. "Coming soon". Null means it can.
  final String? unavailable;

  @override
  Widget build(BuildContext context) {
    final off = unavailable != null;
    return Semantics(
      button: !off,
      selected: off ? null : selected,
      label: off ? '$title, ${unavailable!.toLowerCase()}' : null,
      excludeSemantics: off,
      child: Material(
        color: off ? Colors.transparent : GcColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GcRadius.r12),
          side: selected
              ? const BorderSide(color: GcColors.text, width: 2)
              : off
              ? const BorderSide(color: GcColors.placeholder)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: off ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(GcSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: context.text.button.copyWith(
                          color: off ? GcColors.textMuted : GcColors.text,
                        ),
                      ),
                    ),
                    if (selected)
                      Container(
                        width: GcSpace.s24,
                        height: GcSpace.s24,
                        decoration: const BoxDecoration(
                          color: GcColors.actionPressed,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: GcSpace.s16,
                          color: GcColors.surface,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: GcSpace.s4),
                Text(
                  subtitle,
                  style: context.text.label.copyWith(color: GcColors.textMuted),
                ),
                if (off) ...[
                  const SizedBox(height: GcSpace.s8),
                  GcStatusChip(label: unavailable!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
