import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// InfoCard, safety variant (branding/guidelines.md §7): red100 with red600 text and an icon,
/// so the error never relies on colour alone (§9).
class GcErrorCard extends StatelessWidget {
  const GcErrorCard({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(GcSpace.s16),
        decoration: BoxDecoration(
          color: GcColors.dangerSoft,
          borderRadius: BorderRadius.circular(GcRadius.r20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: GcColors.danger),
            const SizedBox(width: GcSpace.s12),
            Expanded(
              child: Text(
                message,
                style: context.text.bodySm.copyWith(color: GcColors.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
