import 'package:flutter/material.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/format/money.dart';
import '../jobs/job_words.dart';

/// The words the student screens use for a job (browse-jobs minutes D7: "job", never "gig").
extension BrowseJobWords on BrowseJobSummaryDto {
  String get categoryLabel => switch (category) {
    JobCategoryKnown(:final value) => value.label,
    _ => 'Other',
  };

  IconData get categoryIcon => switch (category) {
    JobCategoryKnown(:final value) => value.icon,
    _ => Icons.work_outline,
  };

  /// D14: "Kopi Corner · SS15, Subang Jaya" for a business, the area alone otherwise.
  String get whoAndWhere => [?businessName, ?area].join(' · ');

  /// "2.1 km", measured to the approximate point (D13).
  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  /// "RM16/hr"
  String get rateLabel => '${formatRm(payRateSen)}/hr';

  /// "2 of 4 left"
  String get spotsLeftLabel => '$spotsLeft of $spotsTotal left';
}

extension BrowseJobDetailWords on BrowseJobDetailDto {
  /// The same job as the list shows it, so the detail uses the list's words.
  BrowseJobSummaryDto get asSummary => BrowseJobSummaryDto(
    id: id,
    type: type,
    title: title,
    category: category,
    startsAt: startsAt,
    endsAt: endsAt,
    area: area,
    businessName: businessName,
    ssmVerified: ssmVerified,
    distanceKm: distanceKm,
    approxLatitude: approxLatitude,
    approxLongitude: approxLongitude,
    payRateSen: payRateSen,
    paidMinutes: paidMinutes,
    totalPerWorkerSen: totalPerWorkerSen,
    spotsTotal: spotsTotal,
    spotsLeft: spotsLeft,
  );
}
