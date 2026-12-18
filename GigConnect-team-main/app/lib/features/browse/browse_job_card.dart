import 'package:flutter/material.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/format/kl_time.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_status_chip.dart';
import 'browse_words.dart';

/// GigCard (Figma "GigCard", screen 06) as a student sees it: the category tile, the title,
/// who and where with the distance, the pay and the shift, and the SSM badge.
class BrowseJobCard extends StatelessWidget {
  const BrowseJobCard({super.key, required this.job, required this.onTap});
  final BrowseJobSummaryDto job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final where = [
      if (job.whoAndWhere.isNotEmpty) job.whoAndWhere,
      job.distanceLabel,
    ].join(' · ');
    return Semantics(
      button: true,
      child: Material(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GcRadius.r20),
          child: Padding(
            padding: const EdgeInsets.all(GcSpace.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: GcColors.action,
                    borderRadius: BorderRadius.circular(GcRadius.r20),
                  ),
                  child: Icon(job.categoryIcon, color: GcColors.textOnInverse),
                ),
                const SizedBox(width: GcSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title, style: context.text.title),
                      const SizedBox(height: GcSpace.s4),
                      Text(
                        where,
                        style: context.text.bodySm.copyWith(
                          color: GcColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: GcSpace.s4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: GcSpace.s16,
                            color: GcColors.textMuted,
                          ),
                          const SizedBox(width: GcSpace.s4),
                          Expanded(
                            child: Text(
                              KlTime.shift(job.startsAt, job.endsAt),
                              style: context.text.bodySm,
                            ),
                          ),
                        ],
                      ),
                      if (job.ssmVerified) ...[
                        const SizedBox(height: GcSpace.s8),
                        const GcStatusChip(
                          label: 'SSM verified',
                          tone: GcStatusTone.good,
                          icon: Icons.verified_user_outlined,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: GcSpace.s8),
                // The shift sits under the place, not under the pay as in screen 06, so a
                // long date never squeezes the title at large text sizes.
                // At most a third of the card; a very large text size shrinks it rather
                // than pushing the title out.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width / 3,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topRight,
                    child: Text(job.rateLabel, style: context.text.title),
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
