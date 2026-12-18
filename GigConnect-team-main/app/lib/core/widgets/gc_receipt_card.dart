import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_dashed.dart';

/// One line of a receipt: what it is, how it was worked out, and the amount.
class GcReceiptLine {
  const GcReceiptLine(this.label, this.amount, {this.detail});
  final String label;
  final String amount;

  /// e.g. "RM16.00 × 6 hours".
  final String? detail;
}

/// All the amounts for one decision in one card (design/ui-rules.md, UI-07): the lines, a
/// dashed divider, then the total last and in the largest type.
class GcReceiptCard extends StatelessWidget {
  const GcReceiptCard({
    super.key,
    required this.lines,
    required this.totalLabel,
    required this.total,
    this.note,
  });

  final List<GcReceiptLine> lines;
  final String totalLabel;
  final String total;

  /// One muted line under the total.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final amount = context.text.body.copyWith(fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.label, style: context.text.bodySm),
                      if (line.detail != null)
                        Text(
                          line.detail!,
                          style: context.text.label.copyWith(
                            color: GcColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: GcSpace.s12),
                Text(line.amount, style: amount),
              ],
            ),
            const SizedBox(height: GcSpace.s12),
          ],
          const GcDashedLine(),
          const SizedBox(height: GcSpace.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: Text(totalLabel, style: amount)),
              const SizedBox(width: GcSpace.s12),
              Text(total, style: context.text.h2),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: GcSpace.s4),
            Text(
              note!,
              style: context.text.label.copyWith(color: GcColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// The money card of branding/guidelines.md §6, used for the total on a detail page
/// (UI-07): ink, the total in the balance style, then how it is made up.
class GcMoneyCard extends StatelessWidget {
  const GcMoneyCard({
    super.key,
    required this.label,
    required this.total,
    this.lines = const [],
    this.caption,
  });

  final String label;
  final String total;
  final List<GcReceiptLine> lines;

  /// e.g. "Simulated payment (prototype)".
  final String? caption;

  @override
  Widget build(BuildContext context) {
    const quiet = GcColors.placeholder;
    const loud = GcColors.textOnInverse;
    return Container(
      padding: const EdgeInsets.all(GcSpace.s24),
      decoration: BoxDecoration(
        color: GcColors.surfaceInverse,
        borderRadius: BorderRadius.circular(GcRadius.r28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: context.text.label.copyWith(color: quiet)),
          Text(total, style: context.text.balance.copyWith(color: loud)),
          if (lines.isNotEmpty) ...[
            const SizedBox(height: GcSpace.s8),
            const Divider(height: 1, thickness: 1, color: GcPalette.ink700),
            for (final line in lines) ...[
              const SizedBox(height: GcSpace.s8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.label,
                          style: context.text.bodySm.copyWith(color: loud),
                        ),
                        if (line.detail != null)
                          Text(
                            line.detail!,
                            style: context.text.label.copyWith(color: quiet),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: GcSpace.s12),
                  Text(
                    line.amount,
                    style: context.text.bodySm.copyWith(
                      color: loud,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
          if (caption != null) ...[
            const SizedBox(height: GcSpace.s12),
            Text(caption!, style: context.text.caption.copyWith(color: quiet)),
          ],
        ],
      ),
    );
  }
}
