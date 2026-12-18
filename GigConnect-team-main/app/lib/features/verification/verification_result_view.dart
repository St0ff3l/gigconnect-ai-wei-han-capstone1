import 'package:flutter/material.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import 'status_rows.dart';

/// The automatic tries a check gets (`MAX_AUTOMATIC_TRIES` in the API).
const _tries = 3;

/// Design screen 31, in the layout of design/ui-reference s06: why the last try was
/// rejected, how to do better, and what the user can do next (UI-13).
class VerificationResultView extends StatelessWidget {
  const VerificationResultView({
    super.key,
    required this.item,
    required this.student,
    required this.busy,
    required this.failure,
    required this.onBack,
    required this.onRetry,
    required this.onHumanReview,
    required this.onHome,
  });

  final VerificationItemDto item;
  final bool student;
  final bool busy;
  final String? failure;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onHumanReview;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final left = item.attemptsLeft;
    // The tips follow the photo that failed.
    final selfie = item.checks.any(
      (c) =>
          c.check == VerificationCheckName.faceMatches &&
          c.result == VerificationCheckResult.failed,
    );
    return GcTaskScaffold(
      onBack: onBack,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (left > 0) ...[
            // A new try needs both photos again: a photo that was checked cannot be
            // sent a second time.
            GcButton(
              label: 'Retake photos',
              icon: Icons.photo_camera_outlined,
              onPressed: onRetry,
            ),
            const SizedBox(height: GcSpace.s12),
            VerificationNote(
              left == 1
                  ? '1 of $_tries tries left'
                  : '$left of $_tries tries left',
            ),
          ] else if (item.canRequestHumanReview) ...[
            GcButton(
              label: 'Ask for a human review',
              busy: busy,
              onPressed: onHumanReview,
            ),
            const SizedBox(height: GcSpace.s12),
            const VerificationNote(
              'You have used all $_tries tries. A person on our team can look at your photos once.',
            ),
          ] else ...[
            GcButton(label: 'Go to home', onPressed: onHome),
            const SizedBox(height: GcSpace.s12),
            const VerificationNote(
              'Our team has reviewed your photos and could not verify you.',
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ResultTile(
            icon: Icons.warning_amber_rounded,
            tone: GcStatusTone.bad,
          ),
          const SizedBox(height: GcSpace.s16),
          Text(
            item.type == VerificationType.studentId
                ? "We couldn't verify your ID"
                : "We couldn't verify your identity",
            style: context.text.h1,
          ),
          if (item.reason != null) ...[
            const SizedBox(height: GcSpace.s8),
            Text(
              item.reason!,
              style: context.text.body.copyWith(color: GcColors.textMuted),
            ),
          ],
          if (failure != null) ...[
            const SizedBox(height: GcSpace.s16),
            GcErrorCard(message: failure!),
          ],
          if (item.checks.isNotEmpty) ...[
            const SizedBox(height: GcSpace.s24),
            StatusRows(
              rows: [
                for (final check in item.checks)
                  (
                    icon: check.icon,
                    title: check.title,
                    status: check.outcome,
                    tone: check.tone,
                  ),
              ],
            ),
          ],
          if (left > 0) ...[
            const SizedBox(height: GcSpace.s16),
            _Tips(selfie: selfie),
          ],
          const SizedBox(height: GcSpace.s16),
          Text(
            student
                ? 'Your account stays unverified. You can browse gigs but cannot apply yet.'
                : 'Your account stays unverified, so you cannot post a job yet.',
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// How to do better on the next try (UI-13).
class _Tips extends StatelessWidget {
  const _Tips({required this.selfie});

  /// True when the selfie failed; false when the ID photo did.
  final bool selfie;

  @override
  Widget build(BuildContext context) {
    final tips = selfie
        ? const [
            (Icons.wb_sunny_outlined, 'Face a window or a light'),
            (Icons.face_outlined, 'Take off your hat and sunglasses'),
            (Icons.crop_free, 'Keep your whole face in the frame'),
          ]
        : const [
            (Icons.wb_sunny_outlined, 'Use good light, with no glare'),
            (Icons.crop_free, 'Keep all four corners in the frame'),
            (
              Icons.center_focus_strong_outlined,
              'Hold still so the text is sharp',
            ),
          ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selfie ? 'For a better selfie' : 'For a better ID photo',
            style: context.text.title,
          ),
          for (final (icon, tip) in tips) ...[
            const SizedBox(height: GcSpace.s12),
            Row(
              children: [
                Icon(icon, size: GcSpace.s24, color: GcColors.textMuted),
                const SizedBox(width: GcSpace.s12),
                Expanded(child: Text(tip, style: context.text.bodySm)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The words for each check (screen 31).
extension on VerificationCheckDto {
  String get title => switch (check) {
    VerificationCheckName.photoClear => 'Photo is clear',
    VerificationCheckName.nameMatches => 'Name matches',
    VerificationCheckName.idCurrent => 'ID is current',
    VerificationCheckName.faceMatches => 'Selfie matches your ID',
    _ => 'Other check',
  };

  IconData get icon => switch (check) {
    VerificationCheckName.photoClear => Icons.image_outlined,
    VerificationCheckName.idCurrent => Icons.verified_user_outlined,
    VerificationCheckName.faceMatches => Icons.face_outlined,
    _ => Icons.person_outline,
  };

  String get outcome => switch (result) {
    VerificationCheckResult.passed => 'Passed',
    VerificationCheckResult.failed => 'Failed',
    _ => 'Could not check',
  };

  GcStatusTone get tone => switch (result) {
    VerificationCheckResult.passed => GcStatusTone.good,
    VerificationCheckResult.failed => GcStatusTone.bad,
    _ => GcStatusTone.neutral,
  };
}
