import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/format/kl_time.dart';
import '../../core/format/money.dart';
import '../../core/jobs/browse_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_info_card.dart';
import '../../core/widgets/gc_receipt_card.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import '../jobs/job_words.dart';
import 'browse_words.dart';

/// The safety banner of the job detail (browse-jobs minutes D18).
const safetyBannerText =
    "Never pay to apply. If a poster asks for a deposit, don't pay it. "
    "The exact address is shown after you're accepted.";

/// Design screen 08 in the layout of design/ui-reference s16: one job as a student sees
/// it before acceptance (FR-09). The poster's badges and the safety banner; the area and
/// the distance, never the address (D2). Apply stays locked until the student is verified
/// (D1). No bookmark, no "You meet all N", and the report button comes with FR-19 (D17).
class BrowseJobPage extends StatefulWidget {
  const BrowseJobPage({super.key, required this.jobId});
  final String jobId;

  @override
  State<BrowseJobPage> createState() => _BrowseJobPageState();
}

class _BrowseJobPageState extends State<BrowseJobPage> {
  BrowseJobDetailDto? _job;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final origin = context.read<BrowseOriginHolder>().value;
    // Opened by its address with no place yet (a reload): the list asks for one first.
    if (origin == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.studentHome);
      });
      return;
    }
    setState(() => _failure = null);
    try {
      final job = await context.read<BrowseRepository>().detail(
        widget.jobId,
        origin,
      );
      if (mounted) setState(() => _job = job);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  void _close() =>
      context.canPop() ? context.pop() : context.go(Routes.studentHome);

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
    final words = job.asSummary;
    return GcTaskScaffold(
      onBack: _close,
      bottom: _bottom(job),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: GcColors.action,
                  borderRadius: BorderRadius.circular(GcRadius.r20),
                ),
                child: Icon(words.categoryIcon, color: GcColors.textOnInverse),
              ),
              const SizedBox(width: GcSpace.s12),
              Expanded(
                child: Text(words.categoryLabel, style: context.text.label),
              ),
            ],
          ),
          const SizedBox(height: GcSpace.s12),
          Text(job.title, style: context.text.h1),
          if (words.whoAndWhere.isNotEmpty) ...[
            const SizedBox(height: GcSpace.s4),
            Text(
              words.whoAndWhere,
              style: context.text.bodySm.copyWith(color: GcColors.textMuted),
            ),
          ],
          const SizedBox(height: GcSpace.s12),
          Wrap(
            spacing: GcSpace.s8,
            runSpacing: GcSpace.s8,
            children: [
              if (job.posterVerified)
                const GcStatusChip(
                  label: 'Verified poster',
                  tone: GcStatusTone.good,
                  icon: Icons.verified,
                ),
              if (job.ssmVerified)
                const GcStatusChip(
                  label: 'SSM verified',
                  tone: GcStatusTone.good,
                  icon: Icons.verified_user_outlined,
                ),
            ],
          ),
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
                  detail:
                      '${KlTime.time(job.startsAt)} – ${KlTime.time(job.endsAt)}',
                ),
                const SizedBox(height: GcSpace.s12),
                _Fact(
                  icon: Icons.place_outlined,
                  title: job.area ?? 'Area not given',
                  detail: 'About ${words.distanceLabel} away',
                ),
                const SizedBox(height: GcSpace.s12),
                _Fact(
                  icon: Icons.group_outlined,
                  title: words.spotsLeftLabel,
                  detail: 'Spots for students',
                ),
              ],
            ),
          ),
          const SizedBox(height: GcSpace.s16),
          GcMoneyCard(
            label: 'You receive',
            total: formatRm(job.totalPerWorkerSen),
            lines: [
              GcReceiptLine(
                'Pay',
                formatRm(job.totalPerWorkerSen),
                detail:
                    '${formatRm(job.payRateSen)} × ${hoursWords(job.paidMinutes)}',
              ),
            ],
            caption: 'Simulated payment (prototype)',
          ),
          const SizedBox(height: GcSpace.s16),
          Text('About the job', style: context.text.title),
          const SizedBox(height: GcSpace.s8),
          Text(job.description, style: context.text.bodySm),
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
          const SizedBox(height: GcSpace.s16),
          const GcInfoCard.safety(message: safetyBannerText),
        ],
      ),
    );
  }

  /// One main button (UI-02). Not verified: it leads to verification (D1). Verified: Apply,
  /// which arrives with FR-10 in the next pull request.
  Widget _bottom(BrowseJobDetailDto job) {
    if (!job.canApply) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Get verified first, then you can apply.',
            textAlign: TextAlign.center,
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s8),
          GcButton(
            label: 'Verify to apply',
            icon: Icons.lock_outline,
            onPressed: () => context.push(Routes.verification),
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Applying opens with the next update.',
          textAlign: TextAlign.center,
          style: context.text.bodySm.copyWith(color: GcColors.textMuted),
        ),
        const SizedBox(height: GcSpace.s8),
        const GcButton(label: 'Apply now', onPressed: null),
      ],
    );
  }
}

/// One row of the job's facts, as on the poster's job page (s16).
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
              Text(
                detail,
                style: context.text.bodySm.copyWith(color: GcColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
