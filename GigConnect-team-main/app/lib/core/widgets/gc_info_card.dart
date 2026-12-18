import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// InfoCard (branding/guidelines.md §7; Figma InfoCard). The info variant explains; the
/// safety variant warns, as on the job detail (FR-09). At most one on a screen (UI-12).
class GcInfoCard extends StatelessWidget {
  const GcInfoCard({super.key, required this.message}) : _safety = false;

  /// Figma "Kind=Safety": danger colours and a warning icon.
  const GcInfoCard.safety({super.key, required this.message}) : _safety = true;

  final String message;
  final bool _safety;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: _safety ? GcColors.dangerSoft : GcColors.infoSoft,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _safety ? Icons.warning_amber_rounded : Icons.info_outline,
            color: _safety ? GcColors.danger : GcColors.link,
          ),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            child: Text(
              message,
              style: _safety
                  ? context.text.bodySm.copyWith(color: GcColors.danger)
                  : context.text.bodySm,
            ),
          ),
        ],
      ),
    );
  }
}
