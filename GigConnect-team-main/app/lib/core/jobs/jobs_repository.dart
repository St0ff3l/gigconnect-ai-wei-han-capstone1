import '../../api/generated/gig_connect_api.dart';
import '../api/api_failure.dart';

/// A poster's own jobs (FR-07) and the address search. Every method throws [ApiFailure].
abstract interface class JobsRepository {
  /// Newest first.
  Future<List<JobDto>> myJobs();
  Future<JobDto> myJob(String id);

  /// Saves the form as a draft.
  Future<JobDto> create(JobInputDto job);
  Future<JobDto> update(String id, JobInputDto job);

  /// "Post job": needs a verified poster (BR-02), else fails with VERIFICATION_REQUIRED.
  Future<JobDto> publish(String id);
  Future<JobDto> cancel(String id);
  Future<void> deleteDraft(String id);

  /// Up to 5 places in Malaysia. Call it when the user asks, not on every keystroke.
  Future<List<PlaceDto>> searchPlaces(String query);
}

class ApiJobsRepository implements JobsRepository {
  ApiJobsRepository(this._api);
  final GigConnectApi _api;

  @override
  Future<List<JobDto>> myJobs() => _call(() => _api.jobs.listMyJobs());

  @override
  Future<JobDto> myJob(String id) => _call(() => _api.jobs.getMyJob(id: id));

  @override
  Future<JobDto> create(JobInputDto job) =>
      _call(() => _api.jobs.createJob(body: job));

  @override
  Future<JobDto> update(String id, JobInputDto job) =>
      _call(() => _api.jobs.updateJob(id: id, body: job));

  @override
  Future<JobDto> publish(String id) =>
      _call(() => _api.jobs.publishJob(id: id));

  @override
  Future<JobDto> cancel(String id) => _call(() => _api.jobs.cancelJob(id: id));

  @override
  Future<void> deleteDraft(String id) =>
      _call(() => _api.jobs.deleteDraftJob(id: id));

  @override
  Future<List<PlaceDto>> searchPlaces(String query) =>
      _call(() => _api.places.searchPlaces(search: query));

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }
}
