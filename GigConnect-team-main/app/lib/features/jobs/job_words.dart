import 'package:flutter/material.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/format/kl_time.dart';
import '../../core/format/money.dart';
import '../../core/widgets/gc_status_chip.dart';

/// The words, icons and colours the poster screens use for a job.
extension JobCategoryWords on JobCategoryValue {
  String get label => switch (this) {
    JobCategoryValue.foodAndRetail => 'Food and retail',
    JobCategoryValue.events => 'Events',
    JobCategoryValue.tutoring => 'Tutoring',
    JobCategoryValue.other => 'Other',
  };

  IconData get icon => switch (this) {
    JobCategoryValue.foodAndRetail => Icons.local_cafe_outlined,
    JobCategoryValue.events => Icons.celebration_outlined,
    JobCategoryValue.tutoring => Icons.school_outlined,
    JobCategoryValue.other => Icons.more_horiz,
  };
}

extension JobWords on JobDto {
  String get categoryLabel => switch (category) {
    JobCategoryKnown(:final value) => value.label,
    _ => 'Other',
  };

  IconData get categoryIcon => switch (category) {
    JobCategoryKnown(:final value) => value.icon,
    _ => Icons.work_outline,
  };

  String get statusLabel => switch (status) {
    JobStatus.draft => 'Draft',
    JobStatus.open => 'Open',
    JobStatus.filled => 'Filled',
    JobStatus.inProgress => 'In progress',
    JobStatus.completed => 'Completed',
    JobStatus.cancelled => 'Cancelled',
    JobStatus.expired => 'Expired',
    JobStatus.suspended => 'Suspended',
    _ => 'Unknown',
  };

  GcStatusTone get statusTone => switch (status) {
    JobStatus.draft => GcStatusTone.waiting,
    JobStatus.open ||
    JobStatus.filled ||
    JobStatus.inProgress => GcStatusTone.open,
    JobStatus.suspended => GcStatusTone.bad,
    _ => GcStatusTone.quiet,
  };

  bool get isDraft => status == JobStatus.draft;
  bool get isOpen => status == JobStatus.open;

  /// Posted and not over yet: what the "Open" filter of the poster home lists.
  bool get isLive =>
      status == JobStatus.open ||
      status == JobStatus.filled ||
      status == JobStatus.inProgress;

  /// The place's own name, from a long map address: "Sunway University" out of
  /// "Sunway University, 5, Jalan Universiti, PJS 11, …".
  String get shortLocation => locationName.split(',').first.trim();

  /// The rest of the address after the place's own name; empty when there is none.
  String get locationDetail {
    final comma = locationName.indexOf(',');
    return comma < 0 ? '' : locationName.substring(comma + 1).trim();
  }

  String get spotsLabel => spotsTotal == 1 ? '1 spot' : '$spotsTotal spots';

  /// "8:00am – 2:00pm · 6 hours"
  String get hoursLine =>
      '${KlTime.time(startsAt)} – ${KlTime.time(endsAt)} · ${hoursWords(endsAt.difference(startsAt).inMinutes)}';
}

/// "6 hours", "1 hour", "6.5 hours".
String hoursWords(int minutes) =>
    minutes == 60 ? '1 hour' : '${formatHours(minutes)} hours';
