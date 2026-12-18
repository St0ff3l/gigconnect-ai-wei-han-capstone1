import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'review_queue_repository.dart';

/// The tabs of the queue. Disputes join with scope A2.
enum ReviewQueueTab {
  all('All'),
  verification('Verification'),
  resolved('Resolved');

  const ReviewQueueTab(this.label);
  final String label;
}

sealed class ReviewQueueState extends Equatable {
  const ReviewQueueState({required this.tab, this.waitingCount});

  final ReviewQueueTab tab;

  /// How many cases wait for an Admin, once known. The sidebar shows it on Queue.
  final int? waitingCount;

  @override
  List<Object?> get props => [tab, waitingCount];
}

/// The list is being read (frame A04c).
class ReviewQueueLoading extends ReviewQueueState {
  const ReviewQueueLoading({required super.tab, super.waitingCount});
}

/// Cases wait for an Admin, oldest first (A04).
class ReviewQueueLoaded extends ReviewQueueState {
  const ReviewQueueLoaded({
    required super.tab,
    required super.waitingCount,
    required this.cases,
  });

  final List<ReviewCase> cases;

  @override
  List<Object?> get props => [...super.props, cases];
}

/// Nothing waits (A05).
class ReviewQueueEmpty extends ReviewQueueState {
  const ReviewQueueEmpty({required super.tab, required super.waitingCount});
}

/// The list could not be read (A04d).
class ReviewQueueFailed extends ReviewQueueState {
  const ReviewQueueFailed({required super.tab, super.waitingCount});
}

/// Decided cases, newest first, read only (A04b). The list can be empty.
class ReviewQueueResolved extends ReviewQueueState {
  const ReviewQueueResolved({
    required super.tab,
    required super.waitingCount,
    required this.cases,
  });

  final List<ResolvedCase> cases;

  @override
  List<Object?> get props => [...super.props, cases];
}

class ReviewQueueCubit extends Cubit<ReviewQueueState> {
  ReviewQueueCubit(this._repository)
    : super(const ReviewQueueLoading(tab: ReviewQueueTab.all));

  final ReviewQueueRepository _repository;

  /// The newest read counts; an answer that arrives after the Admin moved on is dropped.
  int _request = 0;
  int? _waitingCount;

  Future<void> load() => _read(state.tab);

  Future<void> select(ReviewQueueTab tab) => _read(tab);

  Future<void> retry() => _read(state.tab);

  Future<void> _read(ReviewQueueTab tab) async {
    final request = ++_request;
    emit(ReviewQueueLoading(tab: tab, waitingCount: _waitingCount));
    try {
      if (tab == ReviewQueueTab.resolved) {
        final cases = [...await _repository.resolved()]
          ..sort((a, b) => b.decidedAt.compareTo(a.decidedAt));
        if (request != _request) return;
        emit(
          ReviewQueueResolved(
            tab: tab,
            waitingCount: _waitingCount,
            cases: cases,
          ),
        );
        return;
      }
      final all = [...await _repository.waiting()]
        ..sort((a, b) => b.waiting.compareTo(a.waiting));
      if (request != _request) return;
      _waitingCount = all.length;
      final shown = tab == ReviewQueueTab.verification
          ? all.where((c) => c.kind == ReviewCaseKind.verification).toList()
          : all;
      emit(
        shown.isEmpty
            ? ReviewQueueEmpty(tab: tab, waitingCount: _waitingCount)
            : ReviewQueueLoaded(
                tab: tab,
                waitingCount: _waitingCount,
                cases: shown,
              ),
      );
    } catch (_) {
      if (request != _request) return;
      emit(ReviewQueueFailed(tab: tab, waitingCount: _waitingCount));
    }
  }
}
