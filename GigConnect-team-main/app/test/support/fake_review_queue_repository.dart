import 'dart:async';

import 'package:gigconnect/features/admin/queue/review_queue_repository.dart';

ReviewCase fakeCase({
  String id = 'V-1042',
  String person = 'Aisyah Rahman',
  Duration waiting = const Duration(days: 3),
  bool involvesYou = false,
}) => ReviewCase(
  id: id,
  title: 'Student ID check',
  person: person,
  kind: ReviewCaseKind.verification,
  waiting: waiting,
  involvesYou: involvesYou,
);

ResolvedCase fakeResolved({
  String id = 'V-1040',
  String person = 'Aisyah Rahman',
  ReviewDecision decision = ReviewDecision.approved,
  String decidedBy = 'Hafiz Omar',
  DateTime? decidedAt,
}) => ResolvedCase(
  id: id,
  title: 'Student ID check',
  person: person,
  kind: ReviewCaseKind.verification,
  decision: decision,
  decidedBy: decidedBy,
  decidedAt: decidedAt ?? DateTime.now(),
);

/// Stands in for the admin endpoints. Set [fail] to make every call throw, or give a
/// [gate] to hold the answers until the test completes it.
class FakeReviewQueueRepository implements ReviewQueueRepository {
  FakeReviewQueueRepository({
    List<ReviewCase>? waitingCases,
    List<ResolvedCase>? resolvedCases,
  }) : waitingCases =
           waitingCases ??
           [
             fakeCase(),
             fakeCase(
               id: 'V-1047',
               person: 'Daniel Tan',
               waiting: const Duration(days: 1),
             ),
           ],
       resolvedCases = resolvedCases ?? [fakeResolved()];

  List<ReviewCase> waitingCases;
  List<ResolvedCase> resolvedCases;
  bool fail = false;
  Completer<void>? gate;
  int waitingCalls = 0;
  int resolvedCalls = 0;

  @override
  Future<List<ReviewCase>> waiting() async {
    waitingCalls++;
    await gate?.future;
    if (fail) throw Exception('offline');
    return waitingCases;
  }

  @override
  Future<List<ResolvedCase>> resolved() async {
    resolvedCalls++;
    await gate?.future;
    if (fail) throw Exception('offline');
    return resolvedCases;
  }
}
