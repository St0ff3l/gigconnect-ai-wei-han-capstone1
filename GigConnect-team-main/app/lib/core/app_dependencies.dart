import '../features/admin/queue/review_queue_repository.dart';
import '../features/admin/queue/sample_review_queue_repository.dart';
import 'auth/auth_repository.dart';
import 'jobs/browse_repository.dart';
import 'jobs/jobs_repository.dart';
import 'location/location_service.dart';
import 'media/photo_picker.dart';
import 'profile/profile_repository.dart';
import 'verification/verification_repository.dart';

/// Everything the app reaches outside itself. Tests pass fakes.
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.verification,
    required this.profile,
    required this.jobs,
    required this.browse,
    required this.location,
    required this.photoPicker,
    required this.reviewQueue,
  });

  /// The real API and the device's camera and photo library.
  factory AppDependencies.live() {
    final auth = ApiAuthRepository();
    return AppDependencies(
      auth: auth,
      verification: ApiVerificationRepository(auth.api),
      profile: ApiProfileRepository(auth.api),
      jobs: ApiJobsRepository(auth.api),
      browse: ApiBrowseRepository(auth.api),
      location: const DeviceLocationService(),
      photoPicker: const DevicePhotoPicker(),
      // Sample cases until the admin endpoints exist (they are Ahmad's part).
      reviewQueue: SampleReviewQueueRepository(),
    );
  }

  final AuthRepository auth;
  final VerificationRepository verification;
  final ProfileRepository profile;
  final JobsRepository jobs;
  final BrowseRepository browse;
  final LocationService location;
  final PhotoPicker photoPicker;
  final ReviewQueueRepository reviewQueue;
}
