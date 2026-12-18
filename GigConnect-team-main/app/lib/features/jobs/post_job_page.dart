import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/format/kl_time.dart';
import '../../core/format/money.dart';
import '../../core/jobs/job_money.dart';
import '../../core/jobs/jobs_repository.dart';
import '../../core/profile/profile_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_icon_button.dart';
import '../../core/widgets/gc_info_card.dart';
import '../../core/widgets/gc_option_card.dart';
import '../../core/widgets/gc_receipt_card.dart';
import '../../core/widgets/gc_task_scaffold.dart';
import '../../core/widgets/gc_text_field.dart';
import '../../core/widgets/place_search_field.dart';
import 'job_words.dart';

/// Design screens 21 to 23 (FR-07), in the layout of design/ui-reference (s11 to s14):
/// post a job in three steps. With [jobId] it edits that
/// job instead. The job is saved as a draft and then published, so a poster who is not
/// verified yet keeps the work (BR-02).
class PostJobPage extends StatefulWidget {
  const PostJobPage({super.key, this.jobId});
  final String? jobId;

  @override
  State<PostJobPage> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _payRate = TextEditingController();
  final _hours = TextEditingController();
  final _requirement = TextEditingController();

  int _step = 0;
  JobCategoryValue? _category;
  DateTime? _date;
  TimeOfDay? _start;
  TimeOfDay? _end;
  ChosenPlace? _place;
  int _spots = 1;
  final _requirements = <String>[];

  /// True while the field for a new requirement is open.
  bool _addingRequirement = false;

  /// The poster's saved address, for "Use my address".
  ChosenPlace? _myAddress;

  /// The job being edited, once loaded; or the draft saved by a first try at posting.
  JobDto? _job;
  bool _loading = false;
  bool _busy = false;
  ApiFailure? _failure;
  Map<String, String> _errors = const {};

  /// True when the job was saved but could not be published because the poster is not
  /// verified yet.
  bool _savedAsDraft = false;

  bool get _editingOpenJob => _job?.isOpen ?? false;

  @override
  void initState() {
    super.initState();
    // Typing repaints the screen: the main button is disabled until its step is filled
    // in (UI-02), and a field's error goes once the poster changes the field.
    _title.addListener(() => _changed(const ['title']));
    _description.addListener(() => _changed(const ['description']));
    _payRate.addListener(() => _changed(const ['payRate']));
    _hours.addListener(() => _changed(const ['hours']));
    _loadContext();
  }

  /// Repaints after the poster changes [fields], dropping the errors shown for them.
  void _changed(List<String> fields) {
    if (!mounted) return;
    setState(() {
      if (fields.any(_errors.containsKey)) {
        _errors = {
          for (final entry in _errors.entries)
            if (!fields.contains(entry.key)) entry.key: entry.value,
        };
      }
    });
  }

  /// True when every field of [step] has something in it. What it holds is checked
  /// when the button is pressed, so the poster is told what is wrong.
  bool _filled(int step) => switch (step) {
    0 =>
      _title.text.trim().isNotEmpty &&
          _category != null &&
          _description.text.trim().isNotEmpty,
    1 => _date != null && _start != null && _end != null && _place != null,
    _ => _payRate.text.trim().isNotEmpty && _hours.text.trim().isNotEmpty,
  };

  @override
  void dispose() {
    for (final c in [_title, _description, _payRate, _hours, _requirement]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadContext() async {
    final jobs = context.read<JobsRepository>();
    final profiles = context.read<ProfileRepository>();
    final id = widget.jobId;
    if (id != null) setState(() => _loading = true);
    try {
      if (id != null) _fill(await jobs.myJob(id));
      final profile = await profiles.profile();
      final (name, lat, lng) = (
        profile.addressName,
        profile.latitude,
        profile.longitude,
      );
      if (name != null && lat != null && lng != null) {
        _myAddress = (
          name: name,
          latitude: lat.toDouble(),
          longitude: lng.toDouble(),
          area: profile.addressArea,
        );
      }
    } on ApiFailure catch (failure) {
      // "Use my address" is a convenience; only a job that fails to load is an error.
      if (id != null && _job == null) _failure = failure;
    }
    if (mounted) setState(() => _loading = false);
  }

  void _fill(JobDto job) {
    final start = KlTime.wallClock(job.startsAt);
    final end = KlTime.wallClock(job.endsAt);
    _job = job;
    _title.text = job.title;
    _description.text = job.description;
    _category = switch (job.category) {
      JobCategoryKnown(:final value) => value,
      _ => JobCategoryValue.other,
    };
    _date = DateTime(start.year, start.month, start.day);
    _start = TimeOfDay(hour: start.hour, minute: start.minute);
    _end = TimeOfDay(hour: end.hour, minute: end.minute);
    _place = (
      name: job.locationName,
      latitude: job.latitude.toDouble(),
      longitude: job.longitude.toDouble(),
      area: job.area,
    );
    _spots = job.spotsTotal;
    _payRate.text = (job.payRateSen / 100).toStringAsFixed(2);
    _hours.text = formatHours(job.paidMinutes);
    _requirements
      ..clear()
      ..addAll(job.requirements);
  }

  DateTime? get _startsAt => _instant(_start);
  DateTime? get _endsAt => _instant(_end);

  DateTime? _instant(TimeOfDay? time) {
    final date = _date;
    if (date == null || time == null) return null;
    return KlTime.instant(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  int? get _shiftMinutes {
    final (start, end) = (_startsAt, _endsAt);
    return start == null || end == null
        ? null
        : end.difference(start).inMinutes;
  }

  Map<String, String> _validate(int step) {
    final errors = <String, String>{};
    if (step == 0) {
      if (_title.text.trim().length < 3) {
        errors['title'] = 'Give the job a title.';
      }
      if (_category == null) errors['category'] = 'Choose a category.';
      if (_description.text.trim().length < 10) {
        errors['description'] = 'Describe the work in a sentence or two.';
      }
    } else if (step == 1) {
      final (start, shift) = (_startsAt, _shiftMinutes);
      if (_date == null) errors['date'] = 'Choose the date.';
      if (_start == null) errors['start'] = 'Choose the start time.';
      if (_end == null) errors['end'] = 'Choose the end time.';
      if (start != null && shift != null) {
        final lead = start.difference(DateTime.now());
        if (shift < JobLimits.paidMinutesMin ||
            shift > JobLimits.paidMinutesMax) {
          errors['end'] = 'End 1 to 12 hours after the start.';
        } else if (lead < JobLimits.startMinLead) {
          errors['date'] = 'The job must start at least 2 hours from now.';
        } else if (lead > JobLimits.startMaxAhead) {
          errors['date'] = 'The job must start within the next 90 days.';
        }
      }
      if (_place == null) {
        errors['place'] = 'Search for the address and pick it from the list.';
      }
    } else {
      final rate = parseRm(_payRate.text);
      final minutes = parseHours(_hours.text);
      if (rate == null ||
          rate < JobLimits.payRateMinSen ||
          rate > JobLimits.payRateMaxSen) {
        errors['payRate'] = 'Enter RM5 to RM200 per hour.';
      }
      if (minutes == null ||
          minutes < JobLimits.paidMinutesMin ||
          minutes > JobLimits.paidMinutesMax) {
        errors['hours'] = 'Enter 1 to 12 hours, in half hours.';
      } else if (minutes > (_shiftMinutes ?? 0)) {
        errors['hours'] = 'Not longer than the shift.';
      }
    }
    return errors;
  }

  void _next() {
    final errors = _validate(_step);
    setState(() {
      _errors = errors;
      if (errors.isEmpty) {
        _step++;
        // Paid hours start as the length of the shift; the poster can lower them for breaks.
        if (_step == 2 && _hours.text.trim().isEmpty) {
          final shift = _shiftMinutes ?? 0;
          _hours.text = formatHours(shift - shift % 30);
        }
      }
    });
  }

  void _back() {
    if (_step == 0 || _savedAsDraft) {
      context.canPop() ? context.pop() : context.go(Routes.posterHome);
    } else {
      setState(() {
        _step--;
        _errors = const {};
        _failure = null;
      });
    }
  }

  Future<void> _pickDate() async {
    final today = KlTime.wallClock(DateTime.now());
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? first.add(const Duration(days: 1)),
      firstDate: first,
      lastDate: first.add(JobLimits.startMaxAhead),
    );
    if (picked == null) return;
    _date = picked;
    _changed(const ['date', 'start', 'end']);
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          (start ? _start : _end) ?? TimeOfDay(hour: start ? 8 : 14, minute: 0),
    );
    if (picked == null) return;
    start ? _start = picked : _end = picked;
    _changed(const ['date', 'start', 'end']);
  }

  void _addRequirement() {
    final text = _requirement.text.trim();
    if (text.isEmpty ||
        _requirements.contains(text) ||
        _requirements.length >= JobLimits.requirementsMax) {
      return;
    }
    setState(() {
      _requirements.add(text);
      _requirement.clear();
      _addingRequirement = false;
    });
  }

  Future<void> _submit() async {
    final errors = _validate(2);
    setState(() => _errors = errors);
    if (errors.isNotEmpty || _busy) return;

    final repository = context.read<JobsRepository>();
    final router = GoRouter.of(context);
    final input = JobInputDto(
      type: JobType.shortTerm,
      title: _title.text.trim(),
      category: JobCategoryKnown(_category!),
      description: _description.text.trim(),
      startsAt: _startsAt!,
      endsAt: _endsAt!,
      locationName: _place!.name,
      latitude: _place!.latitude,
      longitude: _place!.longitude,
      area: _place!.area,
      spotsTotal: _spots,
      payRateSen: parseRm(_payRate.text)!,
      paidMinutes: parseHours(_hours.text)!,
      requirements: List.of(_requirements),
    );
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final existing = _job;
      final saved = existing == null
          ? await repository.create(input)
          : await repository.update(existing.id, input);
      _job = saved;
      if (saved.isOpen) {
        router.go(Routes.job(saved.id));
        return;
      }
      await repository.publish(saved.id);
      router.go('${Routes.posterHome}?posted=1');
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        if (failure.code == 'VERIFICATION_REQUIRED') {
          _savedAsDraft = true;
        } else {
          _failure = failure;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.jobId == null ? 'Post a job' : 'Edit job';
    if (_loading) {
      return GcTaskScaffold(
        title: title,
        close: true,
        onBack: _back,
        child: const Padding(
          padding: EdgeInsets.all(GcSpace.s32),
          child: Center(
            child: CircularProgressIndicator(color: GcColors.action),
          ),
        ),
      );
    }
    if (widget.jobId != null && _job == null) {
      return GcTaskScaffold(
        title: title,
        close: true,
        onBack: _back,
        child: GcErrorCard(
          message: _failure?.message ?? 'We could not find that job.',
        ),
      );
    }
    if (_savedAsDraft) return _draftSaved(context, title);

    final (headline, action) = switch (_step) {
      0 => ('The basics', 'Next: when and where'),
      1 => ('When and where', 'Next: pay and review'),
      _ => ('Pay and review', _editingOpenJob ? 'Save changes' : 'Post job'),
    };
    final last = _step == 2;
    return GcTaskScaffold(
      title: title,
      caption: 'Step ${_step + 1} of 3',
      progress: (filled: _step + 1, total: 3),
      headline: headline,
      close: _step == 0,
      onBack: _back,
      bottom: GcButton(
        label: action,
        busy: last && _busy,
        onPressed: !_filled(_step)
            ? null
            : last
            ? _submit
            : _next,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_failure != null) ...[
            GcErrorCard(message: _failure!.message),
            const SizedBox(height: GcSpace.s16),
          ],
          ...switch (_step) {
            0 => _basics(context),
            1 => _whenAndWhere(context),
            _ => _payAndReview(context),
          },
        ],
      ),
    );
  }

  // Screen 21.
  List<Widget> _basics(BuildContext context) => [
    GcTextField(
      label: 'Job title',
      controller: _title,
      hint: 'e.g. Weekend café crew',
      errorText: _errors['title'],
      textInputAction: TextInputAction.next,
    ),
    const SizedBox(height: GcSpace.s16),
    const _Label('Category'),
    Wrap(
      spacing: GcSpace.s8,
      runSpacing: GcSpace.s8,
      children: [
        for (final category in JobCategoryValue.values)
          GcChip(
            label: category.label,
            icon: category.icon,
            selected: _category == category,
            onTap: () {
              _category = category;
              _changed(const ['category']);
            },
          ),
      ],
    ),
    _ErrorLine(_errors['category']),
    const SizedBox(height: GcSpace.s16),
    const _Label('Job length'),
    // Long-term cannot be chosen until FR-22 is built (leader decision D11, 16 Nov 2026;
    // shown as two cards since the decision of 17 Nov 2026).
    const IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GcOptionCard(
              title: 'Short-term',
              subtitle: 'One day',
              selected: true,
            ),
          ),
          SizedBox(width: GcSpace.s12),
          Expanded(
            child: GcOptionCard(
              title: 'Long-term',
              subtitle: 'One semester',
              unavailable: 'Coming soon',
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: GcSpace.s16),
    GcTextField(
      label: 'Description',
      controller: _description,
      hint: 'What the student will do',
      errorText: _errors['description'],
      maxLines: 3,
      maxLength: 1000,
    ),
  ];

  // Screen 22.
  List<Widget> _whenAndWhere(BuildContext context) {
    final (date, start, end, shift) = (_date, _start, _end, _shiftMinutes);
    return [
      _PickerField(
        label: 'Date',
        icon: Icons.calendar_today_outlined,
        value: date == null
            ? null
            : KlTime.date(
                KlTime.instant(date.year, date.month, date.day, 12, 0),
              ),
        placeholder: 'Choose a date',
        errorText: _errors['date'],
        onTap: _pickDate,
      ),
      const SizedBox(height: GcSpace.s16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _PickerField(
              label: 'Start time',
              icon: Icons.schedule,
              value: start == null
                  ? null
                  : KlTime.clock(start.hour, start.minute),
              placeholder: 'Choose',
              errorText: _errors['start'],
              onTap: () => _pickTime(start: true),
            ),
          ),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            child: _PickerField(
              label: 'End time',
              icon: Icons.schedule,
              value: end == null ? null : KlTime.clock(end.hour, end.minute),
              placeholder: 'Choose',
              errorText: _errors['end'],
              onTap: () => _pickTime(start: false),
            ),
          ),
        ],
      ),
      // Worked out for the poster (UI-08).
      if (shift != null && shift > 0) ...[
        const SizedBox(height: GcSpace.s8),
        Text(
          '${formatHours(shift)}-hour shift',
          style: context.text.label.copyWith(color: GcColors.textMuted),
        ),
      ],
      const SizedBox(height: GcSpace.s16),
      PlaceSearchField(
        label: 'Location',
        search: context.read<JobsRepository>().searchPlaces,
        value: _place,
        saved: _myAddress,
        errorText: _errors['place'],
        onChanged: (place) {
          _place = place;
          _changed(const ['place']);
        },
      ),
      const SizedBox(height: GcSpace.s16),
      const _Label('Students needed'),
      Container(
        padding: const EdgeInsets.all(GcSpace.s16),
        decoration: BoxDecoration(
          color: GcColors.surface,
          borderRadius: BorderRadius.circular(GcRadius.r20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _spots == 1 ? '1 spot' : '$_spots spots',
                    style: context.text.title,
                  ),
                  Text(
                    'Up to ${JobLimits.spotsMax} per job',
                    style: context.text.label.copyWith(
                      color: GcColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            GcIconButton(
              icon: Icons.remove,
              semanticLabel: 'One spot fewer',
              onPressed: () => setState(() {
                if (_spots > JobLimits.spotsMin) _spots--;
              }),
            ),
            const SizedBox(width: GcSpace.s8),
            GcIconButton(
              icon: Icons.add,
              semanticLabel: 'One spot more',
              background: GcColors.surfaceInverse,
              foreground: GcColors.textOnInverse,
              onPressed: () => setState(() {
                if (_spots < JobLimits.spotsMax) _spots++;
              }),
            ),
          ],
        ),
      ),
    ];
  }

  // Screen 23.
  List<Widget> _payAndReview(BuildContext context) {
    final rate = parseRm(_payRate.text);
    final minutes = parseHours(_hours.text);
    final money = rate == null || minutes == null
        ? null
        : JobMoney.of(payRateSen: rate, paidMinutes: minutes);
    String amount(int? sen) => sen == null ? '–' : formatRm(sen);
    final canAdd = _requirements.length < JobLimits.requirementsMax;
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: GcTextField(
              label: 'Pay rate',
              controller: _payRate,
              hint: '16.00',
              prefixText: 'RM',
              suffixText: 'per hour',
              errorText: _errors['payRate'],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            flex: 2,
            child: GcTextField(
              label: 'Paid hours',
              controller: _hours,
              suffixText: 'hrs',
              errorText: _errors['hours'],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: GcSpace.s16),
      GcReceiptCard(
        lines: [
          GcReceiptLine(
            'Worker receives',
            amount(money?.totalPerWorkerSen),
            detail: rate == null || minutes == null
                ? null
                : '${formatRm(rate)} × ${hoursWords(minutes)}',
          ),
          GcReceiptLine('Platform fee (10%)', amount(money?.platformFeeSen)),
        ],
        totalLabel: 'You pay per worker',
        total: amount(money?.posterPaysPerWorkerSen),
        // The most the job can cost (leader decision, 17 Nov 2026).
        note: money == null || _spots < 2
            ? null
            : 'Up to ${formatRm(money.posterPaysPerWorkerSen * _spots)} if all $_spots spots are filled.',
      ),
      const SizedBox(height: GcSpace.s12),
      const GcInfoCard(
        message: 'You pay when you accept a worker. GigConnect holds it until you approve the work.',
      ),
      const SizedBox(height: GcSpace.s16),
      const _Label('Requirements'),
      Wrap(
        spacing: GcSpace.s8,
        runSpacing: GcSpace.s8,
        children: [
          // Every applicant is verified (BR-01), so this one is always there.
          const GcChip(
            label: 'Student ID verified',
            icon: Icons.lock_outline,
            selected: true,
          ),
          for (final requirement in _requirements)
            Semantics(
              label: 'Remove $requirement',
              child: GcChip(
                label: requirement,
                icon: Icons.close,
                selected: true,
                onTap: () => setState(() => _requirements.remove(requirement)),
              ),
            ),
          if (canAdd && !_addingRequirement)
            GcAddChip(
              label: 'Add a requirement',
              onTap: () => setState(() => _addingRequirement = true),
            ),
        ],
      ),
      if (canAdd && _addingRequirement) ...[
        const SizedBox(height: GcSpace.s12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GcTextField(
                label: 'Add a requirement',
                optional: true,
                controller: _requirement,
                hint: 'e.g. Closed-toe shoes',
                maxLength: JobLimits.requirementMaxLength,
                onSubmitted: (_) => _addRequirement(),
              ),
            ),
            const SizedBox(width: GcSpace.s8),
            Padding(
              // Lines the button up with the field under the label.
              padding: const EdgeInsets.only(top: GcSpace.s32),
              child: GcSmallButton(label: 'Add', onPressed: _addRequirement),
            ),
          ],
        ),
      ],
      const SizedBox(height: GcSpace.s16),
      Text('Simulated payment (prototype)', style: context.text.caption),
    ];
  }

  Widget _draftSaved(BuildContext context, String title) => GcTaskScaffold(
    title: title,
    close: true,
    onBack: _back,
    headline: 'Saved as a draft',
    bottom: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GcButton(
          label: 'Verify my identity',
          onPressed: () => context.go(Routes.verification),
        ),
        const SizedBox(height: GcSpace.s8),
        GcButton(
          label: 'Back to home',
          variant: GcButtonVariant.tertiary,
          // Pops, so the screen underneath reloads and shows the draft.
          onPressed: _back,
        ),
      ],
    ),
    child: Text(
      'We verify every poster before a job goes live. Verify your identity, then post this job from "Your jobs".',
      style: context.text.body,
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: GcSpace.s8),
    child: Text(
      text,
      style: context.text.label.copyWith(color: GcColors.textMuted),
    ),
  );
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.text);
  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: GcSpace.s4),
          child: Text(
            text!,
            style: context.text.label.copyWith(color: GcColors.danger),
          ),
        );
}

/// A field that opens a picker: it looks like a FormField but is filled by tapping.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final IconData icon;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label(label),
        Semantics(
          button: true,
          label: '$label: ${value ?? placeholder}',
          excludeSemantics: true,
          child: Material(
            color: GcColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GcRadius.r12),
              side: BorderSide(
                color: errorText == null
                    ? GcColors.placeholder
                    : GcColors.danger,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(GcRadius.r12),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: GcLayout.controlHeight,
                ),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: GcSpace.s16),
                child: Row(
                  children: [
                    Icon(icon, color: GcColors.textMuted, size: GcSpace.s24),
                    const SizedBox(width: GcSpace.s12),
                    Expanded(
                      child: Text(
                        value ?? placeholder,
                        style: context.text.body.copyWith(
                          color: value == null
                              ? GcColors.placeholder
                              : GcColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _ErrorLine(errorText),
      ],
    );
  }
}
