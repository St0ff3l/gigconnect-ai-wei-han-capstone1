import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_status_chip.dart';

/// One line of [StatusRows]: what was checked and how it stands.
typedef StatusRow = ({
  IconData icon,
  String title,
  String status,
  GcStatusTone tone,
});

/// Related results in one white card with dividers, each with its state as a chip
/// (design/ui-reference s06, s07; UI-05, UI-11).
class StatusRows extends StatelessWidget {
  const StatusRows({super.key, required this.rows});
  final List<StatusRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0)
              const Divider(height: 1, color: GcColors.successSoft),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: GcSpace.s16),
              child: Row(
                children: [
                  Icon(row.icon, color: GcColors.textMuted),
                  const SizedBox(width: GcSpace.s12),
                  Expanded(child: Text(row.title, style: context.text.title)),
                  const SizedBox(width: GcSpace.s8),
                  GcStatusChip(label: row.status, tone: row.tone),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The icon tile at the top of a result screen (UI-13).
class ResultTile extends StatelessWidget {
  const ResultTile({super.key, required this.icon, required this.tone});
  final IconData icon;
  final GcStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (fill, colour) = switch (tone) {
      GcStatusTone.good => (GcColors.successSoft, GcColors.successText),
      GcStatusTone.bad => (GcColors.dangerSoft, GcColors.danger),
      _ => (GcColors.warningSoft, GcColors.warningText),
    };
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Icon(icon, color: colour),
    );
  }
}

/// Muted helper text under a button.
class VerificationNote extends StatelessWidget {
  const VerificationNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: context.text.bodySm.copyWith(color: GcColors.textMuted),
  );
}

/// Shown until the first summary arrives, or when it could not be loaded.
class VerificationLoading extends StatelessWidget {
  const VerificationLoading({
    super.key,
    required this.failure,
    required this.onRetry,
  });
  final String? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (failure == null) {
      return const Padding(
        padding: EdgeInsets.all(GcSpace.s32),
        child: Center(child: CircularProgressIndicator(color: GcColors.action)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GcErrorCard(message: failure!),
        const SizedBox(height: GcSpace.s16),
        GcButton(label: 'Try again', onPressed: onRetry),
      ],
    );
  }
}
