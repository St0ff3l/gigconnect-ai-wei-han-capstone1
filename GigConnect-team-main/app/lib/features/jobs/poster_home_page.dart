import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/auth/session_cubit.dart';
import '../../core/format/kl_time.dart';
import '../../core/format/money.dart';
import '../../core/jobs/jobs_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_bottom_nav.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_icon_button.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_tab_scaffold.dart';
import 'job_words.dart';

/// The lists "Your jobs" can show (leader decision, 17 Nov 2026).
enum _Filter { open, drafts, closed }

/// Design screen 20, in the layout of design/ui-reference (s10, s15): the poster's home,
/// with "Your jobs" (FR-07). The money and applicant figures of the design arrive with
/// payments and applications.
class PosterHomePage extends StatefulWidget {
  const PosterHomePage({super.key, this.justPosted = false});

  /// True straight after "Post job": the screen says so.
  final bool justPosted;

  @override
  State<PosterHomePage> createState() => _PosterHomePageState();
}

class _PosterHomePageState extends State<PosterHomePage> {
  List<JobDto>? _jobs;
  VerificationSummaryDto? _verification;
  ApiFailure? _failure;

  /// Null until the poster picks one: the first list that has a job is shown.
  _Filter? _filter;
  late bool _showPosted = widget.justPosted;

  late final GoRouterDelegate _routes = GoRouter.of(context).routerDelegate;
  bool _onTop = true;

  @override
  void initState() {
    super.initState();
    _routes.addListener(_routeChanged);
    _load();
  }

  @override
  void dispose() {
    _routes.removeListener(_routeChanged);
    super.dispose();
  }

  /// Reloads when this screen comes back on top, however the screen above it left:
  /// `context.go` to this address keeps this state and tells nobody.
  void _routeChanged() {
    final matches = _routes.currentConfiguration;
    final onTop =
        matches.isNotEmpty && matches.last.matchedLocation == Routes.posterHome;
    if (onTop && !_onTop) _load();
    _onTop = onTop;
  }

  Future<void> _load() async {
    final jobs = context.read<JobsRepository>();
    final verification = context.read<VerificationRepository>();
    setState(() => _failure = null);
    try {
      final loaded = await jobs.myJobs();
      final summary = await verification.summary();
      if (mounted) {
        setState(() {
          _jobs = loaded;
          _verification = summary;
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  void _open(String route) => context.push(route);

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final firstName = session is SignedIn
        ? session.user.fullName.split(' ').first
        : '';
    final jobs = _jobs ?? const <JobDto>[];
    final summary = _verification;
    final ssmVerified =
        summary?.items.any(
          (i) =>
              i.type == VerificationType.ssm &&
              i.status == VerificationItemStatus.approved,
        ) ??
        false;

    final lists = {
      _Filter.open: jobs.where((j) => j.isLive).toList(),
      _Filter.drafts: jobs.where((j) => j.isDraft).toList(),
      _Filter.closed: jobs.where((j) => !j.isLive && !j.isDraft).toList(),
    };
    final filter =
        _filter ??
        _Filter.values.firstWhere(
          (f) => lists[f]!.isNotEmpty,
          orElse: () => _Filter.open,
        );
    final open = lists[_Filter.open]!;

    return GcTabScaffold(
      tab: GcTab.home,
      home: Routes.posterHome,
      onPost: () => _open(Routes.postJob),
      title: 'Hi, $firstName',
      status: summary == null
          ? null
          : summary.verified
          ? GcStatusChip(
              label: ssmVerified ? 'SSM verified' : 'Verified',
              tone: GcStatusTone.good,
              icon: Icons.verified,
            )
          : const GcStatusChip(label: 'Not verified', icon: Icons.schedule),
      // No tiles of zeros (UI-06): the figures appear with the first open job.
      band: open.isEmpty
          ? null
          : _Summary(
              figures: [
                ('Open jobs', open.length),
                (
                  'Spots to fill',
                  open.fold<int>(0, (sum, j) => sum + j.spotsTotal),
                ),
                ('Drafts', lists[_Filter.drafts]!.length),
              ],
            ),
      children: [
        if (_failure != null) ...[
          GcErrorCard(message: _failure!.message),
          const SizedBox(height: GcSpace.s8),
          GcButton(
            label: 'Try again',
            variant: GcButtonVariant.tertiary,
            onPressed: _load,
          ),
          const SizedBox(height: GcSpace.s16),
        ],
        if (_showPosted) ...[
          _PostedBanner(onDismiss: () => setState(() => _showPosted = false)),
          const SizedBox(height: GcSpace.s16),
        ],
        if (summary != null && !summary.verified) ...[
          _VerifyCard(onVerify: () => _open(Routes.verification)),
          const SizedBox(height: GcSpace.s16),
        ],
        if (_jobs == null && _failure == null)
          const Padding(
            padding: EdgeInsets.all(GcSpace.s24),
            child: Center(
              child: CircularProgressIndicator(color: GcColors.action),
            ),
          )
        else if (_jobs != null && jobs.isEmpty) ...[
          _FirstJobCard(onPost: () => _open(Routes.postJob)),
          const SizedBox(height: GcSpace.s16),
          Row(
            children: [
              const Icon(Icons.lock_outline, color: GcColors.textMuted),
              const SizedBox(width: GcSpace.s8),
              Expanded(
                child: Text(
                  'You pay only when you accept a worker.',
                  style: context.text.bodySm.copyWith(
                    color: GcColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ] else if (jobs.isNotEmpty) ...[
          Text('Your jobs', style: context.text.h2),
          const SizedBox(height: GcSpace.s12),
          Wrap(
            spacing: GcSpace.s8,
            runSpacing: GcSpace.s8,
            children: [
              for (final f in _Filter.values)
                GcChip(
                  label: '${f.label} · ${lists[f]!.length}',
                  selected: f == filter,
                  onTap: () => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: GcSpace.s16),
          if (lists[filter]!.isEmpty)
            Text(
              filter.emptyLine,
              style: context.text.bodySm.copyWith(color: GcColors.textMuted),
            )
          else
            for (final job in lists[filter]!) ...[
              JobCard(job: job, onTap: () => _open(Routes.job(job.id))),
              const SizedBox(height: GcSpace.s12),
            ],
        ],
      ],
    );
  }
}

extension on _Filter {
  String get label => switch (this) {
    _Filter.open => 'Open',
    _Filter.drafts => 'Drafts',
    _Filter.closed => 'Closed',
  };

  String get emptyLine => switch (this) {
    _Filter.open => 'No open jobs. Post one with the plus below.',
    _Filter.drafts => 'No drafts.',
    _Filter.closed => 'No closed jobs yet.',
  };
}

/// The ink card on the band: the poster's figures in one place.
class _Summary extends StatelessWidget {
  const _Summary({required this.figures});
  final List<(String, int)> figures;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: GcSpace.s8,
        vertical: GcSpace.s16,
      ),
      decoration: BoxDecoration(
        color: GcColors.surfaceInverse,
        borderRadius: BorderRadius.circular(GcRadius.r28),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (i, (label, value)) in figures.indexed) ...[
              if (i > 0)
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: GcPalette.ink700,
                ),
              Expanded(
                child: Semantics(
                  label: '$label: $value',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        '$value',
                        style: context.text.h1.copyWith(
                          color: GcColors.textOnInverse,
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.text.label.copyWith(
                          color: GcColors.placeholder,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostedBanner extends StatelessWidget {
  const _PostedBanner({required this.onDismiss});
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        GcSpace.s16,
        GcSpace.s4,
        GcSpace.s4,
        GcSpace.s4,
      ),
      decoration: BoxDecoration(
        color: GcColors.successSoft,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: GcColors.successText),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text('Your job is posted.', style: context.text.button),
            ),
          ),
          GcIconButton(
            icon: Icons.close,
            semanticLabel: 'Dismiss',
            background: Colors.transparent,
            foreground: GcColors.successText,
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

/// What stands between the poster and posting, with its own button.
class _VerifyCard extends StatelessWidget {
  const _VerifyCard({required this.onVerify});
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.warningSoft,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_outlined, color: GcColors.warningText),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Verify to post jobs', style: context.text.button),
                Text(
                  'You can save drafts until then.',
                  style: context.text.label.copyWith(
                    color: GcColors.warningText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: GcSpace.s8),
          GcSmallButton(label: 'Verify', onPressed: onVerify),
        ],
      ),
    );
  }
}

/// The empty state (UI-06): what to do first, and the one action.
class _FirstJobCard extends StatelessWidget {
  const _FirstJobCard({required this.onPost});
  final VoidCallback onPost;

  static const _steps = [
    'Describe the job',
    'Set the date, time and place',
    'Set the pay and review',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GcSpace.s24),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: GcColors.successSoft,
              borderRadius: BorderRadius.circular(GcRadius.r20),
            ),
            child: const Icon(Icons.work_outline, color: GcColors.successText),
          ),
          const SizedBox(height: GcSpace.s16),
          Text('Post your first job', style: context.text.h2),
          const SizedBox(height: GcSpace.s4),
          Text(
            'Hire verified students for a shift. It takes three short steps.',
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s16),
          for (final (i, step) in _steps.indexed) ...[
            if (i > 0) const SizedBox(height: GcSpace.s8),
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: GcColors.successSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: context.text.caption.copyWith(
                      color: GcColors.successText,
                    ),
                  ),
                ),
                const SizedBox(width: GcSpace.s12),
                Expanded(child: Text(step, style: context.text.bodySm)),
              ],
            ),
          ],
          const SizedBox(height: GcSpace.s24),
          GcButton(label: 'Post a job', icon: Icons.add, onPressed: onPost),
        ],
      ),
    );
  }
}

/// GigCard (branding/guidelines.md §7) as the poster sees it in "Your jobs".
class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job, required this.onTap});
  final JobDto job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: GcColors.successSoft,
                        borderRadius: BorderRadius.circular(GcRadius.r20),
                      ),
                      child: Icon(
                        job.categoryIcon,
                        color: GcColors.successText,
                      ),
                    ),
                    const SizedBox(width: GcSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(job.title, style: context.text.title),
                          Text(
                            job.shortLocation,
                            style: context.text.bodySm.copyWith(
                              color: GcColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // The whole card opens the job (UI-09).
                    const Icon(Icons.chevron_right, color: GcColors.textMuted),
                  ],
                ),
                const SizedBox(height: GcSpace.s12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: GcSpace.s16,
                      color: GcColors.textMuted,
                    ),
                    const SizedBox(width: GcSpace.s8),
                    Expanded(
                      child: Text(
                        KlTime.shift(job.startsAt, job.endsAt),
                        style: context.text.bodySm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: GcSpace.s12),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: GcColors.successSoft,
                ),
                const SizedBox(height: GcSpace.s12),
                Row(
                  children: [
                    // The chips wrap under each other when the text is set large.
                    Expanded(
                      child: Wrap(
                        spacing: GcSpace.s8,
                        runSpacing: GcSpace.s4,
                        children: [
                          GcStatusChip(
                            label: job.statusLabel,
                            tone: job.statusTone,
                          ),
                          GcStatusChip(
                            label: job.spotsLabel,
                            tone: GcStatusTone.neutral,
                            icon: Icons.group_outlined,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: GcSpace.s8),
                    Text(
                      '${formatRm(job.payRateSen)}/hr',
                      style: context.text.price,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
