import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/auth/session_cubit.dart';
import '../../core/media/choose_photo.dart';
import '../../core/media/photo_picker.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_checkbox.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_list_row.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import 'status_rows.dart';
import 'upload_row.dart';
import 'verification_cubit.dart';
import 'verification_result_view.dart';

/// Design screens 04 (student), 19 (poster) and 31 (result), in the layout of
/// design/ui-reference (s04 to s07, s21): FR-03, FR-04.
class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VerificationCubit(
        context.read<VerificationRepository>(),
        context.read<PhotoPicker>(),
      )..load(),
      child: const _VerificationView(),
    );
  }
}

class _VerificationView extends StatefulWidget {
  const _VerificationView();

  @override
  State<_VerificationView> createState() => _VerificationViewState();
}

class _VerificationViewState extends State<_VerificationView> {
  bool _consent = false;

  Future<void> _pick(DocumentKindValue kind) async {
    final cubit = context.read<VerificationCubit>();
    final source = await choosePhotoSource(context);
    if (source != null) await cubit.pick(kind, source);
  }

  Future<void> _submit({
    required bool student,
    required bool international,
  }) async {
    final cubit = context.read<VerificationCubit>();
    await cubit.submit(student: student);
    if (!mounted || cubit.state.failure != null) return;
    // A later try is agreed to again.
    setState(() => _consent = false);
    // An international student goes on to the status screen (screen 05, FR-05).
    if (international && !cubit.state.photoChecks.any((i) => i.canSubmit)) {
      context.go(Routes.verificationStatus);
    }
  }

  /// The SSM screen changes the summary, so reload when it closes.
  Future<void> _openSsm() async {
    final cubit = context.read<VerificationCubit>();
    await context.push(Routes.verificationSsm);
    if (mounted) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final student = session is SignedIn && session.isStudent;
    final home = student ? Routes.studentHome : Routes.posterHome;
    void leave() => context.canPop() ? context.pop() : context.go(home);

    return BlocBuilder<VerificationCubit, VerificationState>(
      builder: (context, state) {
        final cubit = context.read<VerificationCubit>();
        if (state.summary == null) {
          return GcTaskScaffold(
            onBack: leave,
            child: VerificationLoading(
              failure: state.failure?.message,
              onRetry: cubit.load,
            ),
          );
        }
        final rejected = state.photoChecks
            .where((i) => i.isRejected)
            .firstOrNull;
        if (rejected != null &&
            !state.retrying &&
            !state.photoChecks.any((i) => i.isOpen)) {
          return VerificationResultView(
            item: rejected,
            student: student,
            busy: state.busy,
            failure: state.failure?.message,
            onBack: leave,
            onRetry: cubit.retry,
            onHumanReview: () => cubit.requestHumanReview(rejected.type),
            onHome: () => context.go(home),
          );
        }
        return state.photoChecks.any((i) => i.canSubmit)
            ? _form(context, state, student: student, leave: leave)
            : _done(context, state, student: student, home: home, leave: leave);
      },
    );
  }

  /// The photos are still to add (s04, s05, s21).
  Widget _form(
    BuildContext context,
    VerificationState state, {
    required bool student,
    required VoidCallback leave,
  }) {
    final idKind = student
        ? DocumentKindValue.studentIdCard
        : DocumentKindValue.idCard;
    final added = [
      idKind,
      DocumentKindValue.selfie,
    ].where((kind) => state.documentId(kind) != null).length;

    Widget photoRow(
      DocumentKindValue kind,
      IconData icon,
      String title,
      String hint,
    ) {
      final slot = state.uploads[kind];
      return UploadRow(
        icon: icon,
        title: title,
        hint: hint,
        state: slot == null
            ? UploadRowState.empty
            : slot.uploading
            ? UploadRowState.uploading
            : UploadRowState.uploaded,
        onTap: state.busy ? null : () => _pick(kind),
      );
    }

    return GcTaskScaffold(
      // Step 2 of the student sign-up (screens 03 to 05).
      caption: student ? 'Step 2 of 3' : null,
      progress: student ? (filled: 2, total: 3) : null,
      onBack: leave,
      headline: student ? 'Verify your student status' : 'Verify your identity',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Explicit consent for the face match (PDPA sensitive data; leader decision
          // D4), right above the button it belongs to (UI-12).
          GcCheckbox(
            value: _consent,
            onChanged: (v) => setState(() => _consent = v),
            label: const Text(
              'I agree that GigConnect compares my selfie with the photo on my ID to verify me.',
            ),
          ),
          const SizedBox(height: GcSpace.s8),
          GcButton(
            label: 'Submit for verification',
            busy: state.busy,
            onPressed: added == 2 && _consent
                ? () => _submit(
                    student: student,
                    international:
                        state.item(VerificationType.intlCompliance) != null,
                  )
                : null,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ID images go 30 days after the last decision that used them (BR-14).
          Text(
            student
                ? 'We check this before you can apply. Your ID photos are deleted 30 days after the check.'
                : 'Two photos and you can post jobs. We delete your ID photos 30 days after the check.',
            style: context.text.body.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s24),
          if (state.failure != null) ...[
            GcErrorCard(message: state.failure!.message),
            const SizedBox(height: GcSpace.s16),
          ],
          Row(
            children: [
              Expanded(child: Text('Required', style: context.text.title)),
              if (added == 2)
                const GcStatusChip(
                  label: '2 of 2 added',
                  tone: GcStatusTone.good,
                )
              else
                Text(
                  '$added of 2 added',
                  style: context.text.label.copyWith(color: GcColors.textMuted),
                ),
            ],
          ),
          const SizedBox(height: GcSpace.s12),
          student
              ? photoRow(
                  idKind,
                  Icons.badge_outlined,
                  'Student ID card',
                  'Front of your card',
                )
              : photoRow(
                  idKind,
                  Icons.badge_outlined,
                  'ID card',
                  'MyKad or passport',
                ),
          const SizedBox(height: GcSpace.s12),
          photoRow(
            DocumentKindValue.selfie,
            Icons.face_outlined,
            'Selfie',
            'No hat or sunglasses',
          ),
          ..._ssmSection(context, state, verified: false),
        ],
      ),
    );
  }

  /// The photos are sent: being checked, or verified (s07).
  Widget _done(
    BuildContext context,
    VerificationState state, {
    required bool student,
    required String home,
    required VoidCallback leave,
  }) {
    final checks = state.photoChecks;
    final checking = checks.any((i) => i.isOpen);
    final verified = state.summary?.verified ?? false;
    final international = state.item(VerificationType.intlCompliance) != null;
    final withTeam = checks.any(
      (i) => i.isOpen && i.waitingOn == VerificationReviewer.admin,
    );

    final (headline, line) = checking
        ? (
            'In review',
            withTeam
                ? 'A person on our team is checking your photos. We will tell you when it is done.'
                : 'We are checking your photos. We will tell you when it is done.',
          )
        : verified
        ? (
            "You're verified",
            student ? 'You can apply for gigs.' : 'You can post jobs now.',
          )
        // An international student whose university has not answered yet (FR-05).
        : (
            'Your photos are verified',
            'Your university still has to confirm that you can take part-time work.',
          );
    final tone = checking ? GcStatusTone.waiting : GcStatusTone.good;
    final status = checking ? 'In review' : 'Verified';

    // The main button is the next useful step (UI-13).
    final posting = verified && !student;
    final waiting = international && !verified;
    final goHome = GcButton(
      label: 'Go to home',
      variant: posting || waiting
          ? GcButtonVariant.tertiary
          : GcButtonVariant.primary,
      onPressed: () => context.go(home),
    );
    final seeStatus = GcButton(
      label: 'See your status',
      variant: waiting ? GcButtonVariant.primary : GcButtonVariant.tertiary,
      onPressed: () => context.go(Routes.verificationStatus),
    );

    return GcTaskScaffold(
      onBack: leave,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (posting) ...[
            GcButton(
              label: 'Post a job',
              onPressed: () => context.go(Routes.postJob),
            ),
            const SizedBox(height: GcSpace.s8),
            goHome,
          ] else if (waiting) ...[
            seeStatus,
            const SizedBox(height: GcSpace.s8),
            goHome,
          ] else ...[
            goHome,
            if (international) ...[
              const SizedBox(height: GcSpace.s8),
              seeStatus,
            ],
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ResultTile(
              icon: checking ? Icons.hourglass_top : Icons.verified,
              tone: tone,
            ),
          ),
          const SizedBox(height: GcSpace.s16),
          Text(headline, textAlign: TextAlign.center, style: context.text.h1),
          const SizedBox(height: GcSpace.s8),
          Text(
            line,
            textAlign: TextAlign.center,
            style: context.text.body.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s24),
          if (state.failure != null) ...[
            GcErrorCard(message: state.failure!.message),
            const SizedBox(height: GcSpace.s16),
          ],
          StatusRows(
            rows: [
              (
                icon: Icons.badge_outlined,
                title: student ? 'Student ID card' : 'ID card',
                status: status,
                tone: tone,
              ),
              (
                icon: Icons.face_outlined,
                title: 'Selfie',
                status: status,
                tone: tone,
              ),
            ],
          ),
          ..._ssmSection(context, state, verified: verified),
        ],
      ),
    );
  }

  /// "Optional": the SSM badge of a business poster, on its own screen (leader
  /// decisions D3 of 16 Nov 2026 and D9 of 18 Nov 2026).
  List<Widget> _ssmSection(
    BuildContext context,
    VerificationState state, {
    required bool verified,
  }) {
    final ssm = state.item(VerificationType.ssm);
    if (ssm == null) return const [];
    final (subtitle, chip) = ssm.isApproved
        ? (
            'Your business registration is confirmed.',
            const GcStatusChip(label: 'SSM verified', tone: GcStatusTone.good),
          )
        : ssm.isOpen
        ? (
            'We are checking your SSM details.',
            const GcStatusChip(label: 'In review'),
          )
        : ssm.isRejected
        ? (
            'We could not verify your SSM details. See why.',
            const GcStatusChip(label: 'Not verified', tone: GcStatusTone.bad),
          )
        : (
            verified ? 'Show students you are a registered business.' : 'For registered businesses. Add your SSM number and certificate.',
            null,
          );
    return [
      const SizedBox(height: GcSpace.s24),
      Text('Optional', style: context.text.title),
      const SizedBox(height: GcSpace.s12),
      GcListRow(
        icon: Icons.storefront_outlined,
        title: 'SSM verified badge',
        subtitle: subtitle,
        chip: chip,
        onTap: ssm.isApproved || ssm.isOpen || state.busy ? null : _openSsm,
      ),
    ];
  }
}
