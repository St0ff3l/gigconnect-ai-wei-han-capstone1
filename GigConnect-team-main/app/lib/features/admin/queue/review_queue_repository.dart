import 'package:equatable/equatable.dart';

/// What a case in the queue is about. Disputes join with scope A2.
enum ReviewCaseKind {
  verification('Verification');

  const ReviewCaseKind(this.label);
  final String label;
}

/// A case that automation could not decide and that waits for an Admin (admin scope A1).
class ReviewCase extends Equatable {
  const ReviewCase({
    required this.id,
    required this.title,
    required this.person,
    required this.kind,
    required this.waiting,
    this.involvesYou = false,
  });

  /// The case number shown under the title, for example `V-1042`.
  final String id;
  final String title;
  final String person;
  final ReviewCaseKind kind;

  /// How long the case has waited.
  final Duration waiting;

  /// True when the case is about the signed-in Admin's own account. An Admin cannot act on
  /// it (admin scope, rule 4). The server decides this; the app only shows it.
  final bool involvesYou;

  @override
  List<Object?> get props => [id, title, person, kind, waiting, involvesYou];
}

enum ReviewDecision {
  approved('Approved'),
  rejected('Rejected');

  const ReviewDecision(this.label);
  final String label;
}

/// A case an Admin has decided. Read only.
class ResolvedCase extends Equatable {
  const ResolvedCase({
    required this.id,
    required this.title,
    required this.person,
    required this.kind,
    required this.decision,
    required this.decidedBy,
    required this.decidedAt,
  });

  final String id;
  final String title;
  final String person;
  final ReviewCaseKind kind;
  final ReviewDecision decision;
  final String decidedBy;
  final DateTime decidedAt;

  @override
  List<Object?> get props => [
    id,
    title,
    person,
    kind,
    decision,
    decidedBy,
    decidedAt,
  ];
}

/// The cases the Admin works through (admin scope A1). Every method throws when the list
/// cannot be read. Until the admin endpoints exist, [SampleReviewQueueRepository] answers.
abstract interface class ReviewQueueRepository {
  /// Cases awaiting an Admin, in any order; the cubit sorts them oldest first.
  Future<List<ReviewCase>> waiting();

  /// Cases already decided, in any order; the cubit sorts them newest first.
  Future<List<ResolvedCase>> resolved();
}
