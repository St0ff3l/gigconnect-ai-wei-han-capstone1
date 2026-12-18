import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/auth/session_cubit.dart';
import '../../core/jobs/browse_repository.dart';
import '../../core/jobs/jobs_repository.dart';
import '../../core/location/location_service.dart';
import '../../core/profile/profile_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_bottom_nav.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_status_chip.dart';
import '../../core/widgets/gc_tab_scaffold.dart';
import '../../core/widgets/place_search_field.dart';
import 'browse_job_card.dart';
import 'filter_sheet.dart';

/// Design screen 06 in the layout of design/ui-reference s20: the student's home. The
/// "Get ready to apply" checklist stays above the list until it is done (browse-jobs
/// minutes D1), then the job list near the student (FR-08) with search (D15) and the
/// filter sheet (screen 32). No earnings card and no quick chips (D19).
class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

enum _Place { asking, found, refused }

class _StudentHomePageState extends State<StudentHomePage> {
  VerificationSummaryDto? _verification;
  ProfileDto? _profile;

  _Place _place = _Place.asking;

  /// True while the student is choosing another area from the "Change" link.
  bool _choosingPlace = false;

  BrowseFilters _filters = const BrowseFilters();
  final _search = TextEditingController();
  Timer? _debounce;

  BrowseJobListDto? _jobs;
  ApiFailure? _failure;
  bool _loading = false;
  int _asked = 0;

  late final GoRouterDelegate _routes = GoRouter.of(context).routerDelegate;
  bool _onTop = true;

  BrowseOriginHolder get _origin => context.read<BrowseOriginHolder>();

  @override
  void initState() {
    super.initState();
    _routes.addListener(_routeChanged);
    _loadChecklist();
    if (_origin.value != null) {
      _place = _Place.found;
      _loadJobs();
    } else {
      _locate();
    }
  }

  @override
  void dispose() {
    _routes.removeListener(_routeChanged);
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Comes back on top (from verification or the profile): the checklist may have moved.
  void _routeChanged() {
    final matches = _routes.currentConfiguration;
    final onTop =
        matches.isNotEmpty &&
        matches.last.matchedLocation == Routes.studentHome;
    if (onTop && !_onTop) _loadChecklist();
    _onTop = onTop;
  }

  Future<void> _loadChecklist() async {
    try {
      final verification = await context
          .read<VerificationRepository>()
          .summary();
      if (!mounted) return;
      final profile = await context.read<ProfileRepository>().profile();
      if (mounted) {
        setState(() {
          _verification = verification;
          _profile = profile;
        });
      }
    } on ApiFailure {
      // The checklist is a guide; the list below still works without it.
    }
  }

  /// D3: the phone's location first; if refused or missing, the area search.
  Future<void> _locate() async {
    setState(() => _place = _Place.asking);
    final result = await context.read<LocationService>().current();
    if (!mounted) return;
    switch (result) {
      case LocationFound(:final latitude, :final longitude):
        _origin.value = BrowseOrigin(latitude: latitude, longitude: longitude);
        setState(() {
          _place = _Place.found;
          _choosingPlace = false;
        });
        _loadJobs();
      case LocationRefused() || LocationUnavailable():
        setState(() => _place = _Place.refused);
    }
  }

  void _chooseArea(ChosenPlace? place) {
    if (place == null) return;
    _origin.value = BrowseOrigin(
      latitude: place.latitude,
      longitude: place.longitude,
      label: place.area ?? place.name.split(',').first,
    );
    setState(() {
      _place = _Place.found;
      _choosingPlace = false;
    });
    _loadJobs();
  }

  String? get _searchText {
    final t = _search.text.trim();
    return t.length < 2 ? null : t;
  }

  void _searchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _loadJobs);
  }

  Future<void> _loadJobs() async {
    final origin = _origin.value;
    if (origin == null) return;
    final ask = ++_asked;
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final jobs = await context.read<BrowseRepository>().list(
        origin,
        _filters,
        search: _searchText,
      );
      if (mounted && ask == _asked) setState(() => _jobs = jobs);
    } on ApiFailure catch (failure) {
      if (mounted && ask == _asked) setState(() => _failure = failure);
    } finally {
      if (mounted && ask == _asked) setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final origin = _origin.value;
    if (origin == null) return;
    final browse = context.read<BrowseRepository>();
    final search = _searchText;
    final chosen = await showFilterSheet(
      context,
      initial: _filters,
      count: (f) async => (await browse.list(origin, f, search: search)).total,
    );
    if (chosen != null && chosen != _filters) {
      setState(() => _filters = chosen);
      _loadJobs();
    }
  }

  void _clearFilters() {
    setState(() => _filters = const BrowseFilters());
    _loadJobs();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final firstName = session is SignedIn
        ? session.user.fullName.split(' ').first
        : '';
    final verification = _verification;
    final steps = _Steps.from(verification, _profile);

    return GcTabScaffold(
      tab: GcTab.home,
      home: Routes.studentHome,
      title: 'Hi, $firstName',
      subtitle: _profile?.universityName,
      status: verification == null
          ? null
          : verification.verified
          ? const GcStatusChip(
              label: 'Verified',
              tone: GcStatusTone.good,
              icon: Icons.verified,
            )
          : steps.inReview
          ? const GcStatusChip(label: 'In review', icon: Icons.schedule)
          : const GcStatusChip(label: 'Not verified', icon: Icons.schedule),
      children: [
        if (verification != null && !steps.allDone) ...[
          _ReadyChecklist(
            steps: steps,
            onVerify: () => context.push(Routes.verification),
            onProfile: () => context.push(Routes.editProfile),
          ),
          const SizedBox(height: GcSpace.s32),
        ],
        if (_place == _Place.refused || _choosingPlace)
          _ChoosePlace(
            refused: _place == _Place.refused,
            search: context.read<JobsRepository>().searchPlaces,
            onChosen: _chooseArea,
            onUseLocation: _locate,
            onCancel: _place == _Place.found
                ? () => setState(() => _choosingPlace = false)
                : null,
          )
        else if (_place == _Place.asking)
          const _Loading()
        else
          ..._list(context),
      ],
    );
  }

  List<Widget> _list(BuildContext context) {
    final jobs = _jobs;
    final label = _origin.value?.label;
    final filtered = _filters.activeCount > 0 || _searchText != null;
    return [
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _search,
              onChanged: _searchChanged,
              onSubmitted: (_) => _loadJobs(),
              textInputAction: TextInputAction.search,
              style: context.text.body,
              decoration: InputDecoration(
                hintText: 'Search café, tutor, usher…',
                prefixIcon: const Icon(Icons.search, color: GcColors.textMuted),
                filled: true,
                fillColor: GcColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(GcRadius.r20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: GcSpace.s12),
          _FilterButton(count: _filters.activeCount, onTap: _openFilters),
        ],
      ),
      const SizedBox(height: GcSpace.s12),
      Row(
        children: [
          const Icon(Icons.place_outlined, size: 20, color: GcColors.textMuted),
          const SizedBox(width: GcSpace.s4),
          Expanded(
            child: Text(
              label == null
                  ? 'Within ${_filters.radiusKm} km of you'
                  : 'Within ${_filters.radiusKm} km of $label',
              style: context.text.bodySm.copyWith(color: GcColors.textMuted),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _choosingPlace = true),
            child: Text(
              'Change',
              style: context.text.button.copyWith(color: GcColors.link),
            ),
          ),
        ],
      ),
      const SizedBox(height: GcSpace.s8),
      Row(
        children: [
          Expanded(child: Text('Jobs near you', style: context.text.h2)),
          if (jobs != null)
            Text(
              jobs.total == 1 ? '1 job' : '${jobs.total} jobs',
              style: context.text.label.copyWith(color: GcColors.textMuted),
            ),
        ],
      ),
      const SizedBox(height: GcSpace.s12),
      if (_failure != null) ...[
        GcErrorCard(message: _failure!.message),
        const SizedBox(height: GcSpace.s8),
        GcButton(
          label: 'Try again',
          variant: GcButtonVariant.tertiary,
          onPressed: _loadJobs,
        ),
      ] else if (jobs == null && _loading)
        const _Loading()
      else if (jobs != null && jobs.jobs.isEmpty)
        _NoJobs(
          filtered: filtered,
          radiusKm: _filters.radiusKm,
          onClear: () {
            _search.clear();
            _clearFilters();
          },
          onWiden: () {
            setState(() => _filters = _filters.copyWith(radiusKm: 25));
            _loadJobs();
          },
        )
      else if (jobs != null)
        for (final job in jobs.jobs) ...[
          BrowseJobCard(
            job: job,
            onTap: () => context.push(Routes.browseJob(job.id)),
          ),
          const SizedBox(height: GcSpace.s12),
        ],
    ];
  }
}

/// The three steps of reference s20, and whether each is done.
class _Steps {
  const _Steps({
    required this.verified,
    required this.inReview,
    required this.profileBuilt,
  });

  factory _Steps.from(VerificationSummaryDto? v, ProfileDto? p) => _Steps(
    verified: v?.verified ?? false,
    inReview:
        v != null &&
        !v.verified &&
        v.items.any(
          (i) =>
              i.status == VerificationItemStatus.pending ||
              i.status == VerificationItemStatus.inReview,
        ),
    // A profile counts as built once it has a skill or an "About me".
    profileBuilt:
        p != null &&
        (p.skills.isNotEmpty || (p.about?.trim().isNotEmpty ?? false)),
  );

  final bool verified;
  final bool inReview;
  final bool profileBuilt;

  /// Step 1, "Create your account", is always done.
  int get done => 1 + (verified ? 1 : 0) + (profileBuilt ? 1 : 0);
  bool get allDone => done == 3;
}

/// Reference s20's "Get ready to apply", with the line of browse-jobs minutes D1 and A1.
class _ReadyChecklist extends StatelessWidget {
  const _ReadyChecklist({
    required this.steps,
    required this.onVerify,
    required this.onProfile,
  });
  final _Steps steps;
  final VoidCallback onVerify;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Get ready to apply', style: context.text.h2)),
            Text(
              '${steps.done} of 3 done',
              style: context.text.label.copyWith(color: GcColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: GcSpace.s8),
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: GcSpace.s8),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: i < steps.done
                        ? GcColors.action
                        : GcColors.actionDisabled,
                    borderRadius: BorderRadius.circular(GcRadius.full),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (!steps.verified) ...[
          const SizedBox(height: GcSpace.s8),
          Text(
            'Get verified first, then you can apply.',
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
        ],
        const SizedBox(height: GcSpace.s16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: GcSpace.s16),
          decoration: BoxDecoration(
            color: GcColors.surface,
            borderRadius: BorderRadius.circular(GcRadius.r20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Step(number: 1, title: 'Create your account', done: true),
              const Divider(height: 1, thickness: 1, color: GcPalette.sand200),
              _Step(
                number: 2,
                title: 'Verify your student status',
                detail: 'Student ID card and a selfie',
                done: steps.verified,
                chip: steps.inReview
                    ? const GcStatusChip(
                        label: 'In review',
                        icon: Icons.schedule,
                      )
                    : null,
                onTap: steps.inReview ? onVerify : null,
                button: steps.verified || steps.inReview
                    ? null
                    : SizedBox(
                        height: 48,
                        child: GcButton(
                          label: 'Verify now',
                          onPressed: onVerify,
                        ),
                      ),
              ),
              const Divider(height: 1, thickness: 1, color: GcPalette.sand200),
              _Step(
                number: 3,
                title: 'Build your profile',
                detail: 'Add skills, or let the AI helper draft it',
                done: steps.profileBuilt,
                onTap: steps.profileBuilt ? null : onProfile,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.done,
    this.detail,
    this.chip,
    this.onTap,
    this.button,
  });
  final int number;
  final String title;
  final String? detail;
  final bool done;
  final Widget? chip;
  final VoidCallback? onTap;
  final Widget? button;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: GcSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? GcColors.action : GcPalette.indigo50,
                  shape: BoxShape.circle,
                ),
                child: done
                    ? const Icon(
                        Icons.check,
                        size: GcSpace.s16,
                        color: GcColors.textOnInverse,
                      )
                    : Text(
                        '$number',
                        style: context.text.caption.copyWith(
                          color: GcPalette.indigo700,
                        ),
                      ),
              ),
              const SizedBox(width: GcSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.button.copyWith(
                        color: done ? GcColors.textMuted : GcColors.text,
                      ),
                    ),
                    if (detail != null && !done)
                      Text(
                        detail!,
                        style: context.text.bodySm.copyWith(
                          color: GcColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (done)
                const GcStatusChip(
                  label: 'Done',
                  tone: GcStatusTone.done,
                  showIcon: false,
                )
              else
                ?chip,
              if (onTap != null && !done) ...[
                const SizedBox(width: GcSpace.s4),
                const Icon(Icons.chevron_right, color: GcColors.textMuted),
              ],
            ],
          ),
          if (button case final b?) ...[const SizedBox(height: GcSpace.s12), b],
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// The ink filter button of screen 06, with the number of filters in use.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: count == 0 ? 'Filters' : 'Filters, $count on',
      // The tap is on this node, since the ones below are left out for a screen reader.
      onTap: onTap,
      excludeSemantics: true,
      child: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: GcColors.action,
        child: Material(
          color: GcColors.surfaceInverse,
          borderRadius: BorderRadius.circular(GcRadius.r20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(GcRadius.r20),
            child: const SizedBox(
              width: 52,
              height: 52,
              child: Icon(Icons.tune, color: GcColors.textOnInverse),
            ),
          ),
        ),
      ),
    );
  }
}

/// D3's fallback, and the "Change" link: search for an area, or try the location again.
class _ChoosePlace extends StatefulWidget {
  const _ChoosePlace({
    required this.refused,
    required this.search,
    required this.onChosen,
    required this.onUseLocation,
    this.onCancel,
  });
  final bool refused;
  final Future<List<PlaceDto>> Function(String) search;
  final ValueChanged<ChosenPlace?> onChosen;
  final VoidCallback onUseLocation;
  final VoidCallback? onCancel;

  @override
  State<_ChoosePlace> createState() => _ChoosePlaceState();
}

class _ChoosePlaceState extends State<_ChoosePlace> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Where should we look?', style: context.text.title),
          const SizedBox(height: GcSpace.s4),
          Text(
            widget.refused
                ? "We couldn't get your location. Search for an area instead."
                : 'Search for an area, or use your location.',
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
          const SizedBox(height: GcSpace.s16),
          PlaceSearchField(
            label: 'Area',
            search: widget.search,
            value: null,
            onChanged: widget.onChosen,
          ),
          const SizedBox(height: GcSpace.s8),
          GcButton(
            label: 'Use my location',
            icon: Icons.my_location,
            variant: GcButtonVariant.tertiary,
            onPressed: widget.onUseLocation,
          ),
          if (widget.onCancel != null)
            GcButton(
              label: 'Keep the current place',
              variant: GcButtonVariant.tertiary,
              onPressed: widget.onCancel,
            ),
        ],
      ),
    );
  }
}

/// Screen 40 with "job" (D7): what to do when nothing matches, and one action (UI-06).
class _NoJobs extends StatelessWidget {
  const _NoJobs({
    required this.filtered,
    required this.radiusKm,
    required this.onClear,
    required this.onWiden,
  });
  final bool filtered;
  final int radiusKm;
  final VoidCallback onClear;
  final VoidCallback onWiden;

  @override
  Widget build(BuildContext context) {
    final widen = !filtered && radiusKm < 25;
    return Container(
      padding: const EdgeInsets.all(GcSpace.s24),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: GcPalette.indigo50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: GcColors.link),
          ),
          const SizedBox(height: GcSpace.s16),
          Text(
            filtered ? 'No jobs match your filters' : 'No jobs near you yet',
            textAlign: TextAlign.center,
            style: context.text.h2,
          ),
          const SizedBox(height: GcSpace.s4),
          Text(
            filtered
                ? 'Try a wider distance or remove a filter.'
                : widen
                ? 'Try a wider distance, or check back later.'
                : 'Check back later.',
            textAlign: TextAlign.center,
            style: context.text.bodySm.copyWith(color: GcColors.textMuted),
          ),
          if (filtered || widen) ...[
            const SizedBox(height: GcSpace.s16),
            GcButton(
              label: filtered ? 'Clear filters' : 'Show jobs within 25 km',
              onPressed: filtered ? onClear : onWiden,
            ),
          ],
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(GcSpace.s24),
    child: Center(child: CircularProgressIndicator(color: GcColors.action)),
  );
}
