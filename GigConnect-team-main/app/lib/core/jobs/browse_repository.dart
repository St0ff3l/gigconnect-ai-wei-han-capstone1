import 'package:flutter/foundation.dart';

import '../../api/generated/gig_connect_api.dart';
import '../api/api_failure.dart';
import '../format/kl_time.dart';

/// The place the list is measured from: the phone's location, or an area the student
/// searched for (browse-jobs minutes D3).
@immutable
class BrowseOrigin {
  const BrowseOrigin({
    required this.latitude,
    required this.longitude,
    this.label,
  });
  final double latitude;
  final double longitude;

  /// The area searched for; null for the phone's location.
  final String? label;
}

/// The student's place while the app is open, shared by the list and the job detail.
/// Kept in memory only; screens read it when they load, so nothing listens to it.
class BrowseOriginHolder {
  BrowseOrigin? value;
}

/// The date choices of the filter sheet (D9).
enum BrowseDay { any, today, thisWeek, picked }

/// The filters of screen 32 with the values of D16.
@immutable
class BrowseFilters {
  const BrowseFilters({
    this.radiusKm = defaultRadiusKm,
    this.minPayRateSen,
    this.category,
    this.day = BrowseDay.any,
    this.pickedDate,
    this.ssmVerifiedOnly = false,
  });

  static const radiusChoicesKm = [1, 3, 5, 10, 25];
  static const defaultRadiusKm = 10;

  /// "Any", "RM12+", "RM15+".
  static const payChoicesSen = <int?>[null, 1200, 1500];

  final int radiusKm;
  final int? minPayRateSen;
  final JobCategoryValue? category;
  final BrowseDay day;

  /// A Kuala Lumpur calendar date, for [BrowseDay.picked].
  final DateTime? pickedDate;
  final bool ssmVerifiedOnly;

  /// Filters other than the default distance: the number on the filter button.
  int get activeCount =>
      (radiusKm != defaultRadiusKm ? 1 : 0) +
      (minPayRateSen != null ? 1 : 0) +
      (category != null ? 1 : 0) +
      (day != BrowseDay.any ? 1 : 0) +
      (ssmVerifiedOnly ? 1 : 0);

  BrowseFilters copyWith({
    int? radiusKm,
    ValueGetter<int?>? minPayRateSen,
    ValueGetter<JobCategoryValue?>? category,
    BrowseDay? day,
    ValueGetter<DateTime?>? pickedDate,
    bool? ssmVerifiedOnly,
  }) => BrowseFilters(
    radiusKm: radiusKm ?? this.radiusKm,
    minPayRateSen: minPayRateSen != null ? minPayRateSen() : this.minPayRateSen,
    category: category != null ? category() : this.category,
    day: day ?? this.day,
    pickedDate: pickedDate != null ? pickedDate() : this.pickedDate,
    ssmVerifiedOnly: ssmVerifiedOnly ?? this.ssmVerifiedOnly,
  );

  /// The start window for [day], in Kuala Lumpur days. "This week" runs to the end of
  /// Sunday. Null ends mean "no limit".
  (DateTime?, DateTime?) window(DateTime now) {
    final t = KlTime.wallClock(now);
    DateTime dayStart(int y, int m, int d) => KlTime.instant(y, m, d, 0, 0);
    switch (day) {
      case BrowseDay.any:
        return (null, null);
      case BrowseDay.today:
        final start = dayStart(t.year, t.month, t.day);
        return (start, start.add(const Duration(days: 1)));
      case BrowseDay.thisWeek:
        final start = dayStart(t.year, t.month, t.day);
        return (start, start.add(Duration(days: 8 - t.weekday)));
      case BrowseDay.picked:
        final d = pickedDate;
        if (d == null) return (null, null);
        final start = dayStart(d.year, d.month, d.day);
        return (start, start.add(const Duration(days: 1)));
    }
  }

  @override
  bool operator ==(Object other) =>
      other is BrowseFilters &&
      other.radiusKm == radiusKm &&
      other.minPayRateSen == minPayRateSen &&
      other.category == category &&
      other.day == day &&
      other.pickedDate == pickedDate &&
      other.ssmVerifiedOnly == ssmVerifiedOnly;

  @override
  int get hashCode => Object.hash(
    radiusKm,
    minPayRateSen,
    category,
    day,
    pickedDate,
    ssmVerifiedOnly,
  );
}

/// Jobs as a student sees them before acceptance (FR-08, FR-09). Every method throws
/// [ApiFailure].
abstract interface class BrowseRepository {
  Future<BrowseJobListDto> list(
    BrowseOrigin origin,
    BrowseFilters filters, {
    String? search,
  });

  Future<BrowseJobDetailDto> detail(String id, BrowseOrigin origin);
}

class ApiBrowseRepository implements BrowseRepository {
  ApiBrowseRepository(this._api, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;
  final GigConnectApi _api;
  final DateTime Function() _clock;

  @override
  Future<BrowseJobListDto> list(
    BrowseOrigin origin,
    BrowseFilters filters, {
    String? search,
  }) {
    final (from, before) = filters.window(_clock());
    final category = filters.category;
    return _call(
      () => _api.browse.browseJobs(
        latitude: origin.latitude,
        longitude: origin.longitude,
        radiusKm: BrowseJobsRadiusKm.fromJson(filters.radiusKm),
        category: category == null ? null : JobCategoryKnown(category),
        minPayRateSen: filters.minPayRateSen,
        startsFrom: from?.toUtc().toIso8601String(),
        startsBefore: before?.toUtc().toIso8601String(),
        search: search,
        ssmVerifiedOnly: filters.ssmVerifiedOnly ? true : null,
      ),
    );
  }

  @override
  Future<BrowseJobDetailDto> detail(String id, BrowseOrigin origin) => _call(
    () => _api.browse.browseJob(
      id: id,
      latitude: origin.latitude,
      longitude: origin.longitude,
    ),
  );

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }
}
