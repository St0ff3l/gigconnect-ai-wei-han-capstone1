import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/media/photo_picker.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_list_row.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import 'status_rows.dart';
import 'verification_cubit.dart';

enum _Step { done, waiting, failed, todo }

/// Design screen 05 (FR-05), in the layout of design/ui-reference s22: an international
/// student sees the process and the status, nothing else (register §2).
class ComplianceStatusPage extends StatelessWidget {
  const ComplianceStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VerificationCubit(
        context.read<VerificationRepository>(),
        context.read<PhotoPicker>(),
      )..load(),
      child: BlocBuilder<VerificationCubit, VerificationState>(
        builder: (context, state) {
          final cubit = context.read<VerificationCubit>();
          void back() => context.go(Routes.verification);
          if (state.summary == null) {
            return GcTaskScaffold(
              title: 'Your status',
              onBack: back,
              child: VerificationLoading(
                failure: state.failure?.message,
                onRetry: cubit.load,
              ),
            );
          }
          return _Status(state: state, onBack: back);
        },
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.state, required this.onBack});
  final VerificationState state;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final photos = state.photoChecks;
    final compliance = state.item(VerificationType.intlCompliance);
    final started = photos.any(
      (i) => i.status != VerificationItemStatus.notStarted,
    );
    final photosApproved =
        photos.isNotEmpty && photos.every((i) => i.isApproved);
    final photosRejected = photos.any((i) => i.isRejected);
    final verified = state.summary?.verified ?? false;
    final notConfirmed = compliance?.isRejected ?? false;
    final inReview = compliance?.status == VerificationItemStatus.inReview;
    final canAskReview = compliance?.canRequestHumanReview ?? false;
    // No office email, or no answer in 14 days: the case waits for an Admin.
    final withTeam = compliance?.waitingOn == VerificationReviewer.admin;

    // The state in a few words, then who is acting (UI-13).
    final (icon, tone, headline, line) = verified
        ? (
            Icons.verified,
            GcStatusTone.good,
            "You're verified",
            'You can apply for gigs.',
          )
        : notConfirmed
        ? (
            Icons.warning_amber_rounded,
            GcStatusTone.bad,
            'Not confirmed',
            compliance!.reason ?? "Your university's international office could not confirm your eligibility.",
          )
        : photosRejected
        ? (
            Icons.warning_amber_rounded,
            GcStatusTone.bad,
            'Photos need attention',
            'We could not verify one of your photos.',
          )
        : !started
        ? (
            Icons.hourglass_top,
            GcStatusTone.waiting,
            'Not started',
            'Add your student ID card and a selfie to begin.',
          )
        : (
            Icons.hourglass_top,
            GcStatusTone.waiting,
            'In review',
            !photosApproved
                ? 'We are checking your photos. You do not need to do anything.'
                : withTeam
                ? 'Our team is checking your status. You do not need to do anything.'
                : 'We are waiting for your university. You do not need to do anything.',
          );

    final steps = <(String, String, _Step, String?)>[
      (
        'Documents uploaded',
        started ? 'Done' : 'Not yet',
        started ? _Step.done : _Step.todo,
        null,
      ),
      (
        'University verification',
        photosApproved
            ? 'Done'
            : photosRejected
            ? 'Needs attention'
            : started
            ? 'In review'
            : 'Pending',
        photosApproved
            ? _Step.done
            : photosRejected
            ? _Step.failed
            : started
            ? _Step.waiting
            : _Step.todo,
        null,
      ),
      (
        'Compliance review',
        (compliance?.isApproved ?? false)
            ? 'Done'
            : notConfirmed
            ? 'Not confirmed'
            : inReview
            ? 'In review'
            : 'Pending',
        (compliance?.isApproved ?? false)
            ? _Step.done
            : notConfirmed
            ? _Step.failed
            : inReview
            ? _Step.waiting
            : _Step.todo,
        // The office gets a one-time link that works for 14 days (leader decision D5,
        // 16 Nov 2026).
        !inReview
            ? null
            : withTeam
            ? 'This is with our team now.'
            : "We emailed your university's international office. They have up to 14 days to confirm you can take part-time work.",
      ),
      (
        'Approval',
        verified
            ? 'Approved'
            : notConfirmed
            ? 'Not approved'
            : 'Pending',
        verified
            ? _Step.done
            : notConfirmed
            ? _Step.failed
            : _Step.todo,
        null,
      ),
    ];

    final home = GcButton(
      label: 'Go to home',
      variant: photosRejected || canAskReview
          ? GcButtonVariant.tertiary
          : GcButtonVariant.primary,
      onPressed: () => context.go(Routes.studentHome),
    );

    return GcTaskScaffold(
      title: 'Your status',
      onBack: onBack,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photosRejected) ...[
            GcButton(
              label: 'See what went wrong',
              onPressed: () => context.go(Routes.verification),
            ),
            const SizedBox(height: GcSpace.s8),
          ] else if (canAskReview) ...[
            GcButton(
              label: 'Ask for a human review',
              busy: state.busy,
              onPressed: () => context
                  .read<VerificationCubit>()
                  .requestHumanReview(VerificationType.intlCompliance),
            ),
            const SizedBox(height: GcSpace.s8),
          ],
          home,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResultTile(icon: icon, tone: tone),
              const SizedBox(width: GcSpace.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(headline, style: context.text.h1),
                    const SizedBox(height: GcSpace.s4),
                    Text(
                      line,
                      style: context.text.bodySm.copyWith(
                        color: GcColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: GcSpace.s24),
          if (state.failure != null) ...[
            GcErrorCard(message: state.failure!.message),
            const SizedBox(height: GcSpace.s16),
          ],
          Container(
            padding: const EdgeInsets.all(GcSpace.s16),
            decoration: BoxDecoration(
              color: GcColors.surface,
              borderRadius: BorderRadius.circular(GcRadius.r20),
            ),
            child: Column(
              children: [
                for (final (index, (title, status, step, detail))
                    in steps.indexed)
                  _StepRow(
                    title: title,
                    status: status,
                    step: step,
                    detail: detail,
                    last: index == steps.length - 1,
                  ),
              ],
            ),
          ),
          // Something useful to do during the wait (leader decision D11, 18 Nov 2026).
          if (started && !verified && !notConfirmed && !photosRejected) ...[
            const SizedBox(height: GcSpace.s24),
            Text('While you wait', style: context.text.title),
            const SizedBox(height: GcSpace.s12),
            GcListRow(
              icon: Icons.auto_awesome_outlined,
              title: 'Build your profile',
              subtitle: 'Add your skills so you are ready to apply',
              onTap: () => context.push(Routes.editProfile),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.status,
    required this.step,
    required this.last,
    this.detail,
  });

  final String title;
  final String status;
  final _Step step;
  final bool last;

  /// Who is acting and how long they have, under the step in progress (UI-13).
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final (fill, icon, iconColour, tone) = switch (step) {
      _Step.done => (
        GcColors.action,
        Icons.check,
        GcColors.textOnInverse,
        GcStatusTone.good,
      ),
      _Step.waiting => (
        GcColors.warningSoft,
        Icons.schedule,
        GcColors.warningText,
        GcStatusTone.waiting,
      ),
      _Step.failed => (
        GcColors.dangerSoft,
        Icons.close,
        GcColors.danger,
        GcStatusTone.bad,
      ),
      _Step.todo => (
        GcColors.surface,
        null,
        GcColors.text,
        GcStatusTone.neutral,
      ),
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: GcSpace.s32,
                height: GcSpace.s32,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: step == _Step.todo
                      ? Border.all(color: GcColors.placeholder, width: 2)
                      : null,
                ),
                child: icon == null
                    ? null
                    : Icon(icon, size: 18, color: iconColour),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    constraints: const BoxConstraints(minHeight: GcSpace.s16),
                    color: GcColors.actionDisabled,
                  ),
                ),
            ],
          ),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : GcSpace.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: GcSpace.s32),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: context.text.title.copyWith(
                              color: step == _Step.todo
                                  ? GcColors.textMuted
                                  : GcColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: GcSpace.s8),
                        // The circle already carries the tick or the cross.
                        GcStatusChip(
                          label: status,
                          tone: tone,
                          showIcon: false,
                        ),
                      ],
                    ),
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: GcSpace.s4),
                    Text(
                      detail!,
                      style: context.text.bodySm.copyWith(
                        color: GcColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
