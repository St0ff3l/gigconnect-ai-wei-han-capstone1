import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/auth/session_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:gigconnect/core/router/app_router.dart';
import 'package:gigconnect/core/router/routes.dart';
import 'package:gigconnect/features/admin/admin_access.dart';
import 'package:gigconnect/features/admin/queue/queue_time_labels.dart';
import 'package:gigconnect/features/admin/queue/review_queue_cubit.dart';
import 'package:gigconnect/features/admin/queue/review_queue_repository.dart';
import 'package:gigconnect/features/admin/queue/sample_review_queue_repository.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_review_queue_repository.dart';
import 'support/pump_app.dart';

const _desktop = Size(1440, 900);

SignedIn _signedIn(UserRole role) => SignedIn(fakeUser(role: role));

Future<FakeAuthRepository> _pumpAdmin(
  WidgetTester tester, {
  FakeReviewQueueRepository? queue,
  UserRole role = UserRole.admin,
}) {
  final auth = FakeAuthRepository()
    ..restoredUser = fakeUser(role: role, fullName: 'Siti Aminah');
  return pumpApp(
    tester,
    repository: auth,
    reviewQueue: queue ?? FakeReviewQueueRepository(),
    size: _desktop,
  );
}

void main() {
  group('router rules for /admin', () {
    final admin = _signedIn(UserRole.admin);
    final superAdmin = _signedIn(UserRole.superAdmin);

    test('an Admin and a super admin open the admin screens', () {
      for (final session in [admin, superAdmin]) {
        expect(sessionRedirect(session, Routes.adminQueue), isNull);
        expect(sessionRedirect(session, Routes.adminUsers), isNull);
        expect(sessionRedirect(session, Routes.adminJobs), isNull);
        expect(sessionRedirect(session, Routes.adminReports), isNull);
        expect(sessionRedirect(session, Routes.adminAuditLog), isNull);
      }
    });

    test('/admin leads to the queue', () {
      expect(sessionRedirect(admin, Routes.admin), Routes.adminQueue);
    });

    test('after sign-in an Admin lands on the queue, not on a home screen', () {
      for (final location in [
        Routes.welcome,
        Routes.logIn,
        Routes.loading,
        Routes.studentHome,
        Routes.posterHome,
        Routes.me,
      ]) {
        expect(sessionRedirect(admin, location), Routes.adminQueue);
        expect(sessionRedirect(superAdmin, location), Routes.adminQueue);
      }
    });

    test('a student is sent home from every admin location', () {
      final student = SignedIn(fakeUser());
      for (final location in [
        Routes.admin,
        Routes.adminQueue,
        Routes.adminAuditLog,
      ]) {
        expect(sessionRedirect(student, location), Routes.studentHome);
      }
    });

    test('a poster is sent home from every admin location', () {
      final poster = SignedIn(
        fakeUser(accountType: AccountType.individualPoster),
      );
      for (final location in [Routes.admin, Routes.adminQueue]) {
        expect(sessionRedirect(poster, location), Routes.posterHome);
      }
    });

    test('a role the app does not know is not an Admin', () {
      final other = SignedIn(fakeUser(role: UserRole.fromJson('AUDITOR')));
      expect(other.isAdmin, isFalse);
      expect(sessionRedirect(other, Routes.adminQueue), Routes.studentHome);
    });

    test('a signed-out visitor is sent to the welcome screen', () {
      expect(
        sessionRedirect(const SignedOut(), Routes.adminQueue),
        Routes.welcome,
      );
    });

    test('while the session is read, the loading screen shows', () {
      expect(
        sessionRedirect(const SessionUnknown(), Routes.adminQueue),
        Routes.loading,
      );
    });

    test('student and poster routes are unchanged', () {
      final student = SignedIn(fakeUser());
      final poster = SignedIn(
        fakeUser(accountType: AccountType.individualPoster),
      );
      expect(sessionRedirect(student, Routes.logIn), Routes.studentHome);
      expect(sessionRedirect(poster, Routes.welcome), Routes.posterHome);
      expect(sessionRedirect(poster, Routes.studentHome), Routes.posterHome);
      expect(sessionRedirect(student, Routes.me), isNull);
      expect(sessionRedirect(poster, Routes.postJob), isNull);
    });

    test('only /admin and what is under it counts as an admin location', () {
      expect(Routes.isAdminLocation('/admin'), isTrue);
      expect(Routes.isAdminLocation('/admin/queue'), isTrue);
      expect(Routes.isAdminLocation('/administrator'), isFalse);
      expect(Routes.isAdminLocation('/poster'), isFalse);
    });

    test('the sidebar says Admin or Super admin', () {
      expect(admin.roleLabel, 'Admin');
      expect(superAdmin.roleLabel, 'Super admin');
    });
  });

  group('ReviewQueueCubit', () {
    late FakeReviewQueueRepository repository;
    setUp(() => repository = FakeReviewQueueRepository());

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'loaded: cases wait, oldest first, and the count is known',
      build: () {
        repository.waitingCases = [
          fakeCase(id: 'V-1047', waiting: const Duration(days: 1)),
          fakeCase(id: 'V-1042', waiting: const Duration(days: 3)),
          fakeCase(id: 'V-1051', waiting: const Duration(hours: 5)),
        ];
        return ReviewQueueCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueLoaded>()
            .having((s) => s.waitingCount, 'waitingCount', 3)
            .having((s) => s.cases.map((c) => c.id).toList(), 'order', [
              'V-1042',
              'V-1047',
              'V-1051',
            ]),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'loading: switching tab shows loading before the list arrives',
      build: () => ReviewQueueCubit(repository),
      act: (cubit) async {
        await cubit.load();
        await cubit.select(ReviewQueueTab.resolved);
      },
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueLoaded>(),
        isA<ReviewQueueLoading>()
            .having((s) => s.tab, 'tab', ReviewQueueTab.resolved)
            .having((s) => s.waitingCount, 'waitingCount', 2),
        isA<ReviewQueueResolved>(),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'empty: nothing waits',
      build: () {
        repository.waitingCases = [];
        return ReviewQueueCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ReviewQueueLoading>(),
        const ReviewQueueEmpty(tab: ReviewQueueTab.all, waitingCount: 0),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'error: a failed read says so and keeps the tab',
      build: () {
        repository.fail = true;
        return ReviewQueueCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ReviewQueueLoading>(),
        const ReviewQueueFailed(tab: ReviewQueueTab.all),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'error: trying again reads the list again',
      build: () {
        repository.fail = true;
        return ReviewQueueCubit(repository);
      },
      act: (cubit) async {
        await cubit.load();
        repository.fail = false;
        await cubit.retry();
      },
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueFailed>(),
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueLoaded>(),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'resolved: decided cases, newest first',
      build: () {
        repository.resolvedCases = [
          fakeResolved(id: 'V-1039', decidedAt: DateTime.utc(2026, 11, 16)),
          fakeResolved(id: 'V-1040', decidedAt: DateTime.utc(2026, 11, 24)),
        ];
        return ReviewQueueCubit(repository);
      },
      act: (cubit) => cubit.select(ReviewQueueTab.resolved),
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueResolved>().having(
          (s) => s.cases.map((c) => c.id).toList(),
          'order',
          ['V-1040', 'V-1039'],
        ),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'resolved: an empty list is still the resolved state',
      build: () {
        repository.resolvedCases = [];
        return ReviewQueueCubit(repository);
      },
      act: (cubit) => cubit.select(ReviewQueueTab.resolved),
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueResolved>().having((s) => s.cases, 'cases', isEmpty),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'error: the resolved tab can fail too, and keeps the waiting count',
      build: () => ReviewQueueCubit(repository),
      act: (cubit) async {
        await cubit.load();
        repository.fail = true;
        await cubit.select(ReviewQueueTab.resolved);
      },
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueLoaded>(),
        isA<ReviewQueueLoading>(),
        const ReviewQueueFailed(tab: ReviewQueueTab.resolved, waitingCount: 2),
      ],
    );

    blocTest<ReviewQueueCubit, ReviewQueueState>(
      'verification tab shows the verification cases',
      build: () => ReviewQueueCubit(repository),
      act: (cubit) => cubit.select(ReviewQueueTab.verification),
      expect: () => [
        isA<ReviewQueueLoading>(),
        isA<ReviewQueueLoaded>().having((s) => s.cases, 'cases', hasLength(2)),
      ],
    );

    test(
      'an answer that arrives after the Admin moved on is dropped',
      () async {
        final slow = Completer<void>();
        repository.gate = slow;
        final cubit = ReviewQueueCubit(repository);
        final first = cubit.select(ReviewQueueTab.resolved);
        repository.gate = null;
        await cubit.select(ReviewQueueTab.verification);
        slow.complete();
        await first;
        expect(cubit.state, isA<ReviewQueueLoaded>());
        expect(cubit.state.tab, ReviewQueueTab.verification);
        await cubit.close();
      },
    );
  });

  group('queue page, as an Admin at 1440 × 900', () {
    testWidgets('A04: the list, with the sidebar of the agreed scope', (
      tester,
    ) async {
      await _pumpAdmin(
        tester,
        queue: FakeReviewQueueRepository(
          waitingCases: [
            fakeCase(),
            fakeCase(
              id: 'V-1047',
              person: 'Nurul Aina',
              waiting: const Duration(days: 1),
            ),
            fakeCase(
              id: 'V-1051',
              person: 'Daniel Tan',
              waiting: const Duration(hours: 5),
              involvesYou: true,
            ),
          ],
        ),
      );
      expect(
        find.text('3 waiting, oldest 3 days. Oldest first.'),
        findsOneWidget,
      );
      expect(find.text('Case'), findsOneWidget);
      expect(find.text('Waiting since'), findsOneWidget);
      expect(find.text('V-1042'), findsOneWidget);
      expect(find.text('Aisyah Rahman'), findsOneWidget);
      expect(find.text('3 days'), findsOneWidget);
      expect(find.text('5 hours'), findsOneWidget);
      expect(find.text('Needs review'), findsNWidgets(2));
      expect(find.text('Involves your account'), findsOneWidget);
      // The Queue item carries the count.
      expect(find.text('3'), findsOneWidget);

      for (final item in ['Queue', 'Users', 'Jobs', 'Reports', 'Audit log']) {
        expect(find.text(item), findsWidgets, reason: item);
      }
      for (final proposed in [
        'Payments',
        'Data requests',
        'Master data',
        'My account',
      ]) {
        expect(find.text(proposed), findsNothing, reason: proposed);
      }
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('A04: no tab for disputes, no chevron, no link to a case', (
      tester,
    ) async {
      await _pumpAdmin(tester);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Verification'), findsWidgets);
      expect(find.text('Resolved'), findsOneWidget);
      expect(find.text('Disputes'), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      expect(find.textContaining('Open a case'), findsNothing);
      expect(find.textContaining('Proposed'), findsNothing);
    });

    testWidgets('A04c: loading shows bars and no cases', (tester) async {
      final queue = FakeReviewQueueRepository()..gate = Completer<void>();
      await _pumpAdmin(tester, queue: queue);
      expect(find.text('Loading the queue.'), findsOneWidget);
      expect(find.text('V-1042'), findsNothing);
      expect(find.text('Waiting since'), findsOneWidget);

      queue.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Loading the queue.'), findsNothing);
      expect(find.text('V-1042'), findsOneWidget);
    });

    testWidgets('A04d: could not load, then Try again loads it', (
      tester,
    ) async {
      final queue = FakeReviewQueueRepository()..fail = true;
      await _pumpAdmin(tester, queue: queue);
      expect(find.text('Could not load the queue.'), findsOneWidget);
      expect(
        find.text(
          'Could not load the queue. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);

      queue.fail = false;
      await tapText(tester, 'Try again');
      expect(find.text('Try again'), findsNothing);
      expect(find.text('V-1042'), findsOneWidget);
    });

    testWidgets('A05: nothing is waiting', (tester) async {
      await _pumpAdmin(
        tester,
        queue: FakeReviewQueueRepository(waitingCases: []),
      );
      expect(find.text('0 waiting. New requests appear here.'), findsOneWidget);
      expect(find.text('Nothing is waiting for review'), findsOneWidget);
      expect(
        find.text('New verification requests will appear here.'),
        findsOneWidget,
      );
      expect(find.text('Case'), findsNothing);
    });

    testWidgets('A04b: resolved cases, read only', (tester) async {
      await _pumpAdmin(
        tester,
        queue: FakeReviewQueueRepository(
          resolvedCases: [
            fakeResolved(),
            fakeResolved(
              id: 'V-1039',
              person: 'Nurul Aina',
              decision: ReviewDecision.rejected,
              decidedBy: 'Siti Aminah',
              decidedAt: DateTime.now().subtract(const Duration(days: 9)),
            ),
          ],
        ),
      );
      await tapText(tester, 'Resolved');
      expect(
        find.text('Decided cases, newest first. Read only.'),
        findsOneWidget,
      );
      for (final heading in ['Decision', 'Decided by', 'When']) {
        expect(find.text(heading), findsOneWidget, reason: heading);
      }
      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('Rejected'), findsOneWidget);
      expect(find.text('Hafiz Omar'), findsOneWidget);
      expect(find.textContaining('Today, '), findsOneWidget);
      expect(find.text('Needs review'), findsNothing);
    });

    testWidgets('A04b: an empty Resolved tab says so', (tester) async {
      await _pumpAdmin(
        tester,
        queue: FakeReviewQueueRepository(resolvedCases: []),
      );
      await tapText(tester, 'Resolved');
      expect(find.text('No decided cases yet.'), findsOneWidget);
      expect(find.text('Decision'), findsNothing);
    });

    testWidgets('the tabs switch back to the waiting list', (tester) async {
      await _pumpAdmin(tester);
      await tapText(tester, 'Resolved');
      await tapText(tester, 'All');
      expect(find.text('V-1042'), findsOneWidget);
      expect(find.text('Approved'), findsNothing);
    });

    testWidgets('a sidebar item without a page opens its title only', (
      tester,
    ) async {
      await _pumpAdmin(tester);
      await tapText(tester, 'Users');
      // The sidebar item and the page title.
      expect(find.text('Users'), findsNWidgets(2));
      expect(find.text('V-1042'), findsNothing);
      expect(find.text('Siti Aminah'), findsOneWidget);
    });

    testWidgets('the queue keeps its count after visiting another item', (
      tester,
    ) async {
      final queue = FakeReviewQueueRepository();
      await _pumpAdmin(tester, queue: queue);
      await tapText(tester, 'Jobs');
      await tapText(tester, 'Queue');
      expect(find.text('V-1042'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      // The shell kept the cubit: one read of the waiting list.
      expect(queue.waitingCalls, 1);
    });

    testWidgets('Sign out signs the Admin out', (tester) async {
      final auth = await _pumpAdmin(tester);
      await tapText(tester, 'Sign out');
      expect(auth.calls, contains('logOut'));
      expect(find.text('Sign out'), findsNothing);
      expect(find.text('Queue'), findsNothing);
    });

    testWidgets('a super admin sees the same sidebar', (tester) async {
      await _pumpAdmin(tester, role: UserRole.superAdmin);
      expect(find.text('Super admin'), findsOneWidget);
      expect(find.text('Users'), findsOneWidget);
      expect(find.text('V-1042'), findsOneWidget);
    });

    testWidgets('a student who asks for /admin never sees the queue', (
      tester,
    ) async {
      final auth = FakeAuthRepository()..restoredUser = fakeUser();
      await pumpApp(tester, repository: auth);
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go(Routes.adminQueue);
      await tester.pumpAndSettle();
      expect(find.text('Queue'), findsNothing);
      expect(find.text('Sign out'), findsNothing);
      expect(find.text('Waiting since'), findsNothing);
    });
  });

  group('time labels', () {
    test('waiting', () {
      expect(waitingLabel(const Duration(days: 3)), '3 days');
      expect(waitingLabel(const Duration(days: 1, hours: 20)), '1 day');
      expect(waitingLabel(const Duration(hours: 5)), '5 hours');
      expect(waitingLabel(const Duration(hours: 1)), '1 hour');
      expect(waitingLabel(const Duration(minutes: 12)), '12 minutes');
      expect(waitingLabel(Duration.zero), '1 minute');
    });

    test('decided: today in Kuala Lumpur, otherwise the date', () {
      // 02:42 UTC is 10:42 in Kuala Lumpur.
      final now = DateTime.utc(2026, 11, 25, 6);
      expect(
        decidedLabel(DateTime.utc(2026, 11, 25, 2, 42), now),
        'Today, 10:42',
      );
      expect(decidedLabel(DateTime.utc(2026, 11, 16, 3), now), '16 Nov');
      // 17:00 UTC on the 24th is already the 25th in Kuala Lumpur.
      expect(decidedLabel(DateTime.utc(2026, 11, 24, 17), now), 'Today, 01:00');
    });
  });

  group('SampleReviewQueueRepository', () {
    test('answers with dummy cases, one about the signed-in Admin', () async {
      final repository = SampleReviewQueueRepository();
      final waiting = await repository.waiting();
      expect(waiting, hasLength(3));
      expect(waiting.where((c) => c.involvesYou), hasLength(1));
      final people = {
        ...waiting.map((c) => c.person),
        for (final c in await repository.resolved()) c.person,
      };
      expect(people, {'Aisyah Rahman', 'Nurul Aina', 'Daniel Tan'});
    });

    test('decided today reads as today whatever the clock says', () async {
      final repository = SampleReviewQueueRepository(
        clock: () => DateTime.utc(2026, 11, 25, 6),
      );
      final resolved = await repository.resolved();
      expect(
        decidedLabel(resolved.first.decidedAt, DateTime.utc(2026, 11, 25, 6)),
        'Today, 10:42',
      );
    });
  });
}
