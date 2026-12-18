import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/jobs/job_money.dart';
import 'package:gigconnect/core/jobs/jobs_repository.dart';

/// Screens 21 to 23's example: a café shift, RM16 an hour for 6 hours, 4 spots.
JobDto fakeJob({
  String id = 'job-1',
  JobStatus status = JobStatus.open,
  String title = 'Weekend café crew',
  DateTime? startsAt,
}) {
  final start =
      startsAt ?? DateTime.utc(2026, 11, 21, 0, 0); // 8am in Kuala Lumpur
  final money = JobMoney.of(payRateSen: 1600, paidMinutes: 360);
  final live = status == JobStatus.draft || status == JobStatus.open;
  return JobDto(
    id: id,
    status: status,
    type: JobType.shortTerm,
    title: title,
    category: JobCategory.foodAndRetail,
    description: 'Weekend breakfast rush, training included.',
    startsAt: start,
    endsAt: start.add(const Duration(hours: 6)),
    locationName: 'Kopi Corner, SS15, Subang Jaya, Selangor',
    latitude: 3.0757,
    longitude: 101.5864,
    spotsTotal: 4,
    payRateSen: 1600,
    paidMinutes: 360,
    requirements: const ['BM + English'],
    totalPerWorkerSen: money.totalPerWorkerSen,
    platformFeeSen: money.platformFeeSen,
    posterPaysPerWorkerSen: money.posterPaysPerWorkerSen,
    canEdit: live,
    canCancel: live,
    publishedAt: status == JobStatus.draft ? null : start,
    createdAt: start,
  );
}

/// Stands in for the jobs API, keeping the poster's jobs in memory.
class FakeJobsRepository implements JobsRepository {
  FakeJobsRepository({List<JobDto>? jobs}) : jobs = jobs ?? [];

  final List<JobDto> jobs;

  /// Makes [publish] fail, e.g. with VERIFICATION_REQUIRED.
  ApiFailure? publishFailure;
  JobInputDto? lastInput;
  final placeSearches = <String>[];
  final calls = <String>[];

  @override
  Future<List<JobDto>> myJobs() async => List.of(jobs);

  @override
  Future<JobDto> myJob(String id) async => jobs.firstWhere((j) => j.id == id);

  @override
  Future<JobDto> create(JobInputDto job) async {
    lastInput = job;
    final saved = _from('job-${jobs.length + 1}', JobStatus.draft, job);
    jobs.insert(0, saved);
    return saved;
  }

  @override
  Future<JobDto> update(String id, JobInputDto job) async {
    lastInput = job;
    return _replace(id, (old) => _from(id, old.status, job));
  }

  @override
  Future<JobDto> publish(String id) async {
    calls.add('publish');
    if (publishFailure != null) throw publishFailure!;
    return _replace(id, (old) => _withStatus(old, JobStatus.open));
  }

  @override
  Future<JobDto> cancel(String id) async {
    calls.add('cancel');
    return _replace(id, (old) => _withStatus(old, JobStatus.cancelled));
  }

  @override
  Future<void> deleteDraft(String id) async {
    calls.add('deleteDraft');
    jobs.removeWhere((j) => j.id == id);
  }

  @override
  Future<List<PlaceDto>> searchPlaces(String query) async {
    placeSearches.add(query);
    if (query.contains('nowhere')) return [];
    return [
      PlaceDto(
        name: '$query, SS15, Subang Jaya, Selangor',
        latitude: 3.0757,
        longitude: 101.5864,
        area: 'SS15, Subang Jaya',
      ),
    ];
  }

  JobDto _replace(String id, JobDto Function(JobDto) change) {
    final index = jobs.indexWhere((j) => j.id == id);
    return jobs[index] = change(jobs[index]);
  }

  JobDto _withStatus(JobDto job, JobStatus status) => JobDto(
    id: job.id,
    status: status,
    type: job.type,
    title: job.title,
    category: job.category,
    description: job.description,
    startsAt: job.startsAt,
    endsAt: job.endsAt,
    locationName: job.locationName,
    area: job.area,
    latitude: job.latitude,
    longitude: job.longitude,
    spotsTotal: job.spotsTotal,
    payRateSen: job.payRateSen,
    paidMinutes: job.paidMinutes,
    requirements: job.requirements,
    totalPerWorkerSen: job.totalPerWorkerSen,
    platformFeeSen: job.platformFeeSen,
    posterPaysPerWorkerSen: job.posterPaysPerWorkerSen,
    canEdit: status == JobStatus.draft || status == JobStatus.open,
    canCancel: status == JobStatus.draft || status == JobStatus.open,
    publishedAt: job.publishedAt,
    createdAt: job.createdAt,
  );

  JobDto _from(String id, JobStatus status, JobInputDto job) {
    final money = JobMoney.of(
      payRateSen: job.payRateSen,
      paidMinutes: job.paidMinutes,
    );
    return JobDto(
      id: id,
      status: status,
      type: job.type,
      title: job.title,
      category: job.category,
      description: job.description,
      startsAt: job.startsAt,
      endsAt: job.endsAt,
      locationName: job.locationName,
      latitude: job.latitude,
      longitude: job.longitude,
      spotsTotal: job.spotsTotal,
      payRateSen: job.payRateSen,
      paidMinutes: job.paidMinutes,
      requirements: job.requirements,
      totalPerWorkerSen: money.totalPerWorkerSen,
      platformFeeSen: money.platformFeeSen,
      posterPaysPerWorkerSen: money.posterPaysPerWorkerSen,
      canEdit: true,
      canCancel: true,
      createdAt: job.startsAt,
    );
  }
}
