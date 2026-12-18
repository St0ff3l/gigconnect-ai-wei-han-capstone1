import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// An empty list on a desktop screen: one white card with a mint icon tile, a headline and
/// an optional line under it (design/ui-rules.md, UI-06). Used by the admin queue.
class GcEmptyCard extends StatelessWidget {
  const GcEmptyCard({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.check,
    this.minHeight = 0,
    this.iconTileSize = 44,
  });

  final String title;
  final String? message;
  final IconData icon;
  final double minHeight;
  final double iconTileSize;

  @override
  Widget build(BuildContext context) {
    final line = message;
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(GcSpace.s32),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconTileSize,
            height: iconTileSize,
            decoration: BoxDecoration(
              color: GcColors.action,
              borderRadius: BorderRadius.circular(GcRadius.r12),
            ),
            child: Icon(icon, color: GcColors.textOnInverse),
          ),
          const SizedBox(height: GcSpace.s16),
          Text(title, style: context.text.h2, textAlign: TextAlign.center),
          if (line != null) ...[
            const SizedBox(height: GcSpace.s8),
            Text(
              line,
              style: context.text.bodySm.copyWith(color: GcColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
