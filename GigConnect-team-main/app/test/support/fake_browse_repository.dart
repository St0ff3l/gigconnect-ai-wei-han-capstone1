import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/jobs/browse_repository.dart';
import 'package:gigconnect/core/location/location_service.dart';

/// A job as the student list shows it. Kopi Corner's example of screens 06 and 08.
BrowseJobDetailDto browseJob({
  String id = 'job-1',
  String title = 'Weekend café crew',
  JobCategoryValue category = JobCategoryValue.foodAndRetail,
  String? area = 'SS15, Subang Jaya',
  String? businessName = 'Kopi Corner',
  bool ssmVerified = true,
  num distanceKm = 2.1,
  int payRateSen = 1600,
  int paidMinutes = 360,
  int spotsTotal = 4,
  bool canApply = false,
  List<String> requirements = const ['BM + English', 'Closed-toe shoes'],
  DateTime? startsAt,
}) {
  final start = startsAt ?? DateTime.utc(2026, 12, 12, 0); // Sat 8am in KL
  return BrowseJobDetailDto(
    id: id,
    type: JobType.shortTerm,
    title: title,
    category: JobCategoryKnown(category),
    startsAt: start,
    endsAt: start.add(const Duration(hours: 6)),
    area: area,
    businessName: businessName,
    ssmVerified: ssmVerified,
    distanceKm: distanceKm,
    approxLatitude: 3.0771,
    approxLongitude: 101.5880,
    payRateSen: payRateSen,
    paidMinutes: paidMinutes,
    totalPerWorkerSen: payRateSen * paidMinutes ~/ 60,
    spotsTotal: spotsTotal,
    spotsLeft: spotsTotal,
    description: 'Take orders and serve food during the weekend breakfast rush. Training and meals included.',
    requirements: requirements,
    posterVerified: true,
    canApply: canApply,
    applyBlockedBy: canApply ? null : ApplyBlock.verificationRequired,
  );
}

BrowseJobSummaryDto summaryOf(BrowseJobDetailDto j) => BrowseJobSummaryDto(
  id: j.id,
  type: j.type,
  title: j.title,
  category: j.category,
  startsAt: j.startsAt,
  endsAt: j.endsAt,
  area: j.area,
  businessName: j.businessName,
  ssmVerified: j.ssmVerified,
  distanceKm: j.distanceKm,
  approxLatitude: j.approxLatitude,
  approxLongitude: j.approxLongitude,
  payRateSen: j.payRateSen,
  paidMinutes: j.paidMinutes,
  totalPerWorkerSen: j.totalPerWorkerSen,
  spotsTotal: j.spotsTotal,
  spotsLeft: j.spotsLeft,
);

class FakeBrowseRepository implements BrowseRepository {
  FakeBrowseRepository({List<BrowseJobDetailDto>? jobs})
    : jobs = jobs ?? [browseJob()];

  final List<BrowseJobDetailDto> jobs;

  /// Every list request: the place, the filters and the search.
  final requests = <(BrowseOrigin, BrowseFilters, String?)>[];
  ApiFailure? failure;

  @override
  Future<BrowseJobListDto> list(
    BrowseOrigin origin,
    BrowseFilters filters, {
    String? search,
  }) async {
    requests.add((origin, filters, search));
    if (failure != null) throw failure!;
    final found = jobs.where((j) {
      final category = j.category;
      if (filters.category != null &&
          (category is! JobCategoryKnown ||
              category.value != filters.category)) {
        return false;
      }
      if ((filters.minPayRateSen ?? 0) > j.payRateSen) return false;
      if (filters.ssmVerifiedOnly && !j.ssmVerified) return false;
      if (j.distanceKm > filters.radiusKm) return false;
      if (search != null &&
          !j.title.toLowerCase().contains(search.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
    return BrowseJobListDto(
      total: found.length,
      jobs: found.map(summaryOf).toList(),
    );
  }

  @override
  Future<BrowseJobDetailDto> detail(String id, BrowseOrigin origin) async {
    if (failure != null) throw failure!;
    return jobs.firstWhere((j) => j.id == id);
  }
}

class FakeLocationService implements LocationService {
  FakeLocationService([this.result = const LocationFound(3.0757, 101.5864)]);
  LocationResult result;
  int asked = 0;

  @override
  Future<LocationResult> current() async {
    asked++;
    return result;
  }
}
