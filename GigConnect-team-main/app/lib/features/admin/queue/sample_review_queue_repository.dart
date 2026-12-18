import '../../../core/format/kl_time.dart';
import 'review_queue_repository.dart';

/// Answers with fixed dummy cases, so the queue works before the admin endpoints exist.
/// Swap it for an API repository in `AppDependencies.live()` when they do.
class SampleReviewQueueRepository implements ReviewQueueRepository {
  SampleReviewQueueRepository({
    this.delay = Duration.zero,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// How long each call takes, to see the loading state by hand.
  final Duration delay;
  final DateTime Function() _clock;

  @override
  Future<List<ReviewCase>> waiting() async {
    await Future<void>.delayed(delay);
    return const [
      ReviewCase(
        id: 'V-1042',
        title: 'Student ID check',
        person: 'Aisyah Rahman',
        kind: ReviewCaseKind.verification,
        waiting: Duration(days: 3),
      ),
      ReviewCase(
        id: 'V-1047',
        title: 'Student ID check',
        person: 'Nurul Aina',
        kind: ReviewCaseKind.verification,
        waiting: Duration(days: 1),
      ),
      ReviewCase(
        id: 'V-1051',
        title: 'Student ID check',
        person: 'Daniel Tan',
        kind: ReviewCaseKind.verification,
        waiting: Duration(hours: 5),
        involvesYou: true,
      ),
    ];
  }

  @override
  Future<List<ResolvedCase>> resolved() async {
    await Future<void>.delayed(delay);
    final now = _clock();
    final today = KlTime.wallClock(now);
    return [
      ResolvedCase(
        id: 'V-1040',
        title: 'Student ID check',
        person: 'Aisyah Rahman',
        kind: ReviewCaseKind.verification,
        decision: ReviewDecision.approved,
        decidedBy: 'Siti Aminah',
        decidedAt: KlTime.instant(today.year, today.month, today.day, 10, 42),
      ),
      ResolvedCase(
        id: 'V-1039',
        title: 'Student ID check',
        person: 'Nurul Aina',
        kind: ReviewCaseKind.verification,
        decision: ReviewDecision.rejected,
        decidedBy: 'Hafiz Omar',
        decidedAt: now.subtract(const Duration(days: 9)),
      ),
    ];
  }
}
