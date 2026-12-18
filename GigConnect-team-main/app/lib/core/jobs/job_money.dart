/// The totals of screen 23, for the preview before a job is saved. The API works them out
/// the same way (`api/src/modules/jobs/job-money.ts`) and its answer is what gets stored.
class JobMoney {
  const JobMoney._(this.totalPerWorkerSen, this.platformFeeSen);

  /// BR-05: the platform fee is 10% of the pay, charged to the poster on top.
  factory JobMoney.of({required int payRateSen, required int paidMinutes}) {
    final total = (payRateSen * paidMinutes / 60).round();
    return JobMoney._(total, (total * 10 / 100).round());
  }

  final int totalPerWorkerSen;
  final int platformFeeSen;
  int get posterPaysPerWorkerSen => totalPerWorkerSen + platformFeeSen;
}

/// The limits of leader decision D13 (16 Nov 2026), checked again by the API.
abstract final class JobLimits {
  static const payRateMinSen = 500;
  static const payRateMaxSen = 20000;
  static const paidMinutesMin = 60;
  static const paidMinutesMax = 720;
  static const spotsMin = 1;
  static const spotsMax = 10;
  static const startMinLead = Duration(hours: 2);
  static const startMaxAhead = Duration(days: 90);
  static const requirementsMax = 5;
  static const requirementMaxLength = 40;
}
