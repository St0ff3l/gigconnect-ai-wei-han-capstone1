import 'dart:async';

import 'package:flutter/material.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/format/kl_time.dart';
import '../../core/format/money.dart';
import '../../core/jobs/browse_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../jobs/job_words.dart';

/// Screen 32: the filter sheet, with the values of browse-jobs minutes D16, the date filter
/// (D9) and "SSM verified only" (D6). Returns the chosen filters, or null when dismissed.
Future<BrowseFilters?> showFilterSheet(
  BuildContext context, {
  required BrowseFilters initial,
  required Future<int> Function(BrowseFilters) count,
}) => showModalBottomSheet<BrowseFilters>(
  context: context,
  isScrollControlled: true,
  backgroundColor: GcColors.background,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(GcLayout.sheetTopRadius),
    ),
  ),
  builder: (_) => FilterSheet(initial: initial, count: count),
);

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.count});
  final BrowseFilters initial;
  final Future<int> Function(BrowseFilters) count;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late BrowseFilters _filters = widget.initial;
  int? _count;
  Timer? _debounce;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    _recount();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _set(BrowseFilters filters) {
    setState(() => _filters = filters);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _recount);
  }

  /// "Show 14 jobs": the count follows the filters; a slower, older answer is ignored.
  Future<void> _recount() async {
    final ask = ++_asked;
    try {
      final n = await widget.count(_filters);
      if (mounted && ask == _asked) setState(() => _count = n);
    } catch (_) {
      if (mounted && ask == _asked) setState(() => _count = null);
    }
  }

  Future<void> _pickDate() async {
    final today = KlTime.wallClock(DateTime.now());
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _filters.pickedDate ?? first,
      firstDate: first,
      // Jobs start at most 90 days ahead (post-a-job decision D13).
      lastDate: first.add(const Duration(days: 90)),
    );
    if (picked != null) {
      _set(_filters.copyWith(day: BrowseDay.picked, pickedDate: () => picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = _filters;
    final picked = f.pickedDate;
    final count = _count;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GcLayout.pageInset,
          GcSpace.s12,
          GcLayout.pageInset,
          GcSpace.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: GcSpace.s4,
                decoration: BoxDecoration(
                  color: GcPalette.sand400,
                  borderRadius: BorderRadius.circular(GcRadius.full),
                ),
              ),
            ),
            const SizedBox(height: GcSpace.s16),
            Row(
              children: [
                Expanded(child: Text('Filters', style: context.text.h2)),
                TextButton(
                  onPressed: () => _set(const BrowseFilters()),
                  child: Text(
                    'Reset',
                    style: context.text.button.copyWith(color: GcColors.link),
                  ),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Group(
                      label: 'Distance',
                      children: [
                        for (final km in BrowseFilters.radiusChoicesKm)
                          GcChip(
                            label: '$km km',
                            showCheck: false,
                            selected: f.radiusKm == km,
                            onTap: () => _set(f.copyWith(radiusKm: km)),
                          ),
                      ],
                    ),
                    _Group(
                      label: 'Pay per hour',
                      children: [
                        for (final sen in BrowseFilters.payChoicesSen)
                          GcChip(
                            label: sen == null
                                ? 'Any'
                                : '${formatRm(sen).replaceAll('.00', '')}+',
                            showCheck: false,
                            selected: f.minPayRateSen == sen,
                            onTap: () =>
                                _set(f.copyWith(minPayRateSen: () => sen)),
                          ),
                      ],
                    ),
                    _Group(
                      label: 'Category',
                      children: [
                        for (final c in JobCategoryValue.values)
                          GcChip(
                            label: c.label,
                            icon: c.icon,
                            showCheck: false,
                            selected: f.category == c,
                            // Tapping the chosen category again clears it.
                            onTap: () => _set(
                              f.copyWith(
                                category: () => f.category == c ? null : c,
                              ),
                            ),
                          ),
                      ],
                    ),
                    _Group(
                      label: 'Date',
                      children: [
                        for (final (day, label) in [
                          (BrowseDay.any, 'Any day'),
                          (BrowseDay.today, 'Today'),
                          (BrowseDay.thisWeek, 'This week'),
                        ])
                          GcChip(
                            label: label,
                            showCheck: false,
                            selected: f.day == day,
                            onTap: () => _set(f.copyWith(day: day)),
                          ),
                        GcChip(
                          label: f.day == BrowseDay.picked && picked != null
                              ? _dayLabel(picked)
                              : 'Pick a date',
                          icon: Icons.calendar_today_outlined,
                          showCheck: false,
                          selected: f.day == BrowseDay.picked,
                          onTap: _pickDate,
                        ),
                      ],
                    ),
                    const SizedBox(height: GcSpace.s8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'SSM verified only',
                            style: context.text.body,
                          ),
                        ),
                        Switch(
                          value: f.ssmVerifiedOnly,
                          activeThumbColor: GcColors.surface,
                          activeTrackColor: GcColors.action,
                          inactiveThumbColor: GcColors.surface,
                          inactiveTrackColor: GcPalette.sand400,
                          trackOutlineColor: const WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                          onChanged: (on) =>
                              _set(f.copyWith(ssmVerifiedOnly: on)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: GcSpace.s16),
            GcButton(
              label: switch (count) {
                null => 'Show jobs',
                0 => 'No jobs match',
                1 => 'Show 1 job',
                _ => 'Show $count jobs',
              },
              onPressed: count == 0
                  ? null
                  : () => Navigator.pop(context, _filters),
            ),
          ],
        ),
      ),
    );
  }

  /// "Sat 12 Dec"
  static String _dayLabel(DateTime d) {
    final day = KlTime.date(KlTime.instant(d.year, d.month, d.day, 12, 0));
    final parts = day.replaceAll(',', '').split(' ');
    return '${parts[0]} ${parts[1]} ${parts[2]}';
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.label, required this.children});
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: GcSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.label),
          const SizedBox(height: GcSpace.s8),
          Wrap(spacing: GcSpace.s8, runSpacing: GcSpace.s8, children: children),
        ],
      ),
    );
  }
}
