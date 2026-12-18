import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/format/kl_time.dart';
import '../../core/format/money.dart';
import '../../core/jobs/jobs_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_icon_button.dart';
import '../../core/widgets/gc_receipt_card.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import 'job_words.dart';

/// One of the poster's own jobs: what was posted, and post, edit, cancel or delete it
/// (FR-07). Not in the Figma file; laid out as design/ui-reference s16. Applicants
/// (screen 24) come with FR-11.
class JobPage extends StatefulWidget {
  const JobPage({super.key, required this.jobId});
  final String jobId;

  @override
  State<JobPage> createState() => _JobPageState();
}

class _JobPageState extends State<JobPage> {
  JobDto? _job;
  bool _busy = false;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    _run((jobs) => jobs.myJob(widget.jobId));
  }

  void _close() =>
      context.canPop() ? context.pop() : context.go(Routes.posterHome);

  /// Runs one request and shows the job it returns, or its failure.
  Future<void> _run(Future<JobDto> Function(JobsRepository) request) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final job = await request(context.read<JobsRepository>());
      if (mounted) setState(() => _job = job);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit() async {
    await context.push(Routes.editJob(widget.jobId));
    if (mounted) await _run((jobs) => jobs.myJob(widget.jobId));
  }

  Future<void> _cancel() async {
    if (await _confirm(
      title: 'Cancel this job?',
      message: 'Students will no longer see it. This cannot be undone.',
      action: 'Cancel job',
    )) {
      await _run((jobs) => jobs.cancel(widget.jobId));
    }
  }

  Future<void> _delete() async {
    if (!await _confirm(
      title: 'Delete this draft?',
      message: 'The draft is removed. This cannot be undone.',
      action: 'Delete draft',
    )) {
      return;
    }
    if (!mounted) return;
    final repository = context.read<JobsRepository>();
    setState(() => _busy = true);
    try {
      await repository.deleteDraft(widget.jobId);
      if (mounted) _close();
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _failure = failure;
          _busy = false;
        });
      }
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: GcColors.surface,
          title: Text(title, style: context.text.title),
          content: Text(message, style: context.text.bodySm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Keep it',
                style: context.text.button.copyWith(color: GcColors.link),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                action,
                style: context.text.button.copyWith(color: GcColors.danger),
              ),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final job = _job;
    if (job == null) {
      return GcTaskScaffold(
        onBack: _close,
        child: _failure == null
            ? const Padding(
                padding: EdgeInsets.all(GcSpace.s32),
                child: Center(
                  child: CircularProgressIndicator(color: GcColors.action),
                ),
              )
            : GcErrorCard(message: _failure!.message),
      );
    }
    return GcTaskScaffold(
      onBack: _close,
      // A draft's main button posts it, so editing moves up here.
      action: job.isDraft && job.canEdit
          ? GcIconButton(
              icon: Icons.edit_outlined,
              semanticLabel: 'Edit job',
              background: GcColors.surface,
              onPressed: _edit,
            )
          : null,
      bottom: _actions(job),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_failure != null) ...[
            GcErrorCard(message: _failure!.message),
            const SizedBox(height: GcSpace.s8),
            if (_failure!.code == 'VERIFICATION_REQUIRED') ...[
              GcButton(
                label: 'Verify my identity',
                variant: GcButtonVariant.tertiary,
                onPressed: () => context.go(Routes.verification),
              ),
              const SizedBox(height: GcSpace.s8),
            ],
            const SizedBox(height: GcSpace.s8),
          ],
          Row(
            children: [
              GcStatusChip(label: job.statusLabel, tone: job.statusTone),
              const SizedBox(width: GcSpace.s8),
              Flexible(
                child: Text(job.categoryLabel, style: context.text.label),
              ),
            ],
          ),
          const SizedBox(height: GcSpace.s8),
          Text(job.title, style: context.text.h1),
          const SizedBox(height: GcSpace.s8),
          Text(job.description, style: context.text.bodySm),
          const SizedBox(height: GcSpace.s16),
          Container(
            padding: const EdgeInsets.all(GcSpace.s16),
            decoration: BoxDecoration(
              color: GcColors.surface,
              borderRadius: BorderRadius.circular(GcRadius.r20),
            ),
            child: Column(
              children: [
                _Fact(
                  icon: Icons.calendar_today_outlined,
                  title: KlTime.date(job.startsAt),
                  detail: job.hoursLine,
                ),
                const SizedBox(height: GcSpace.s12),
                _Fact(
                  icon: Icons.place_outlined,
                  title: job.shortLocation,
                  detail: job.locationDetail,
                ),
                const SizedBox(height: GcSpace.s12),
                _Fact(
                  icon: Icons.group_outlined,
                  title: job.spotsLabel,
                  detail: 'Students needed',
                ),
              ],
            ),
          ),
          const SizedBox(height: GcSpace.s16),
          GcMoneyCard(
            label: 'You pay per worker',
            total: formatRm(job.posterPaysPerWorkerSen),
            lines: [
              GcReceiptLine(
                'Worker receives',
                formatRm(job.totalPerWorkerSen),
                detail:
                    '${formatRm(job.payRateSen)} × ${hoursWords(job.paidMinutes)}',
              ),
              GcReceiptLine('Platform fee (10%)', formatRm(job.platformFeeSen)),
            ],
            caption: 'Simulated payment (prototype)',
          ),
          const SizedBox(height: GcSpace.s16),
          Text('Requirements', style: context.text.title),
          const SizedBox(height: GcSpace.s8),
          Wrap(
            spacing: GcSpace.s8,
            runSpacing: GcSpace.s8,
            children: [
              const GcChip(label: 'Student ID verified'),
              for (final requirement in job.requirements)
                GcChip(label: requirement),
            ],
          ),
        ],
      ),
    );
  }

  /// The fixed buttons (UI-02, UI-03): one mint action, and the destructive one as red
  /// text beside it. A job that is over has none.
  Widget? _actions(JobDto job) {
    final destructive = job.isDraft
        ? GcButton(
            label: 'Delete draft',
            variant: GcButtonVariant.destructive,
            onPressed: _delete,
          )
        : job.canCancel
        ? GcButton(
            label: 'Cancel job',
            variant: GcButtonVariant.destructive,
            onPressed: _cancel,
          )
        : null;
    final primary = job.isDraft
        ? GcButton(
            label: 'Post job',
            busy: _busy,
            onPressed: () => _run((jobs) => jobs.publish(widget.jobId)),
          )
        : job.canEdit
        ? GcButton(
            label: 'Edit job',
            icon: Icons.edit_outlined,
            onPressed: _edit,
          )
        : null;
    if (destructive == null || primary == null) return destructive ?? primary;
    return Row(
      children: [
        Expanded(child: destructive),
        const SizedBox(width: GcSpace.s12),
        Expanded(child: primary),
      ],
    );
  }
}

/// One row of the job's facts: an icon tile, the fact, and its detail.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: GcColors.background,
            borderRadius: BorderRadius.circular(GcRadius.r12),
          ),
          child: Icon(icon, color: GcColors.text),
        ),
        const SizedBox(width: GcSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.button),
              if (detail.isNotEmpty)
                Text(
                  detail,
                  style: context.text.bodySm.copyWith(
                    color: GcColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
