import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/format/kl_time.dart';
import 'package:gigconnect/core/jobs/browse_repository.dart';
import 'package:gigconnect/core/location/location_service.dart';
import 'package:gigconnect/features/browse/browse_job_page.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_browse_repository.dart';
import 'support/fake_profile_repository.dart';
import 'support/fake_verification_repository.dart';
import 'support/pump_app.dart';

/// Browse jobs (FR-08, FR-09) with the leader decisions of 20 Nov and 10 Dec 2026.
void main() {
  VerificationSummaryDto verifiedStudent() => fakeSummary([
    fakeItem(
      VerificationType.studentId,
      status: VerificationItemStatus.approved,
    ),
    fakeItem(
      VerificationType.identity,
      status: VerificationItemStatus.approved,
    ),
  ], verified: true);

  Future<FakeBrowseRepository> pumpStudent(
    WidgetTester tester, {
    FakeBrowseRepository? browse,
    FakeLocationService? location,
    VerificationSummaryDto? verification,
    ProfileDto? profile,
  }) async {
    final repo = browse ?? FakeBrowseRepository();
    await pumpApp(
      tester,
      repository: FakeAuthRepository()..restoredUser = fakeUser(),
      browse: repo,
      location: location,
      verification: FakeVerificationRepository(current: verification),
      profile: FakeProfileRepository(current: profile),
    );
    return repo;
  }

  testWidgets(
    'the home keeps "Get ready to apply" above the jobs near the student (D1, D14)',
    (tester) async {
      final location = FakeLocationService();
      final browse = await pumpStudent(tester, location: location);

      expect(find.text('Hi, Aisyah'), findsOneWidget);
      expect(find.text('Not verified'), findsOneWidget);
      expect(find.text('Get ready to apply'), findsOneWidget);
      expect(find.text('1 of 3 done'), findsOneWidget);
      expect(
        find.text('Get verified first, then you can apply.'),
        findsOneWidget,
      );
      expect(find.text('Verify now'), findsOneWidget);

      // D3: the phone's location, asked once, is where the list is measured from.
      expect(location.asked, 1);
      expect(browse.requests.single.$1.latitude, 3.0757);
      expect(find.text('Within 10 km of you'), findsOneWidget);
      expect(find.text('Weekend café crew'), findsOneWidget);
      expect(
        find.text('Kopi Corner · SS15, Subang Jaya · 2.1 km'),
        findsOneWidget,
      );
      expect(find.text('RM16.00/hr'), findsOneWidget);
      expect(find.text('SSM verified'), findsOneWidget);
      // D5 and D19: no "Top matches" label, no earnings card.
      expect(find.text('Top matches'), findsNothing);
      expect(find.textContaining('Earned'), findsNothing);
    },
  );

  testWidgets('an individual poster is not named; only the area shows (D14)', (
    tester,
  ) async {
    await pumpStudent(
      tester,
      browse: FakeBrowseRepository(
        jobs: [browseJob(businessName: null, ssmVerified: false)],
      ),
    );
    expect(find.text('SS15, Subang Jaya · 2.1 km'), findsOneWidget);
    expect(find.text('SSM verified'), findsNothing);
  });

  testWidgets(
    'the checklist goes once the student is verified and has a profile',
    (tester) async {
      await pumpStudent(
        tester,
        verification: verifiedStudent(),
        profile: fakeProfile(about: 'Barista at weekends.'),
      );
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Get ready to apply'), findsNothing);
      expect(find.text('Weekend café crew'), findsOneWidget);
    },
  );

  testWidgets('a refused location falls back to the area search (D3)', (
    tester,
  ) async {
    final browse = await pumpStudent(
      tester,
      location: FakeLocationService(const LocationRefused()),
    );
    expect(find.text('Where should we look?'), findsOneWidget);
    expect(browse.requests, isEmpty);

    await enterField(tester, 'Area', 'Subang');
    await tester.ensureVisible(find.bySemanticsLabel('Search'));
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    final result = find.bySemanticsLabel('Subang, SS15, Subang Jaya, Selangor');
    await tester.ensureVisible(result);
    await tester.tap(result);
    await tester.pumpAndSettle();

    expect(browse.requests.single.$1.label, 'SS15, Subang Jaya');
    expect(find.text('Within 10 km of SS15, Subang Jaya'), findsOneWidget);
    expect(find.text('Weekend café crew'), findsOneWidget);
  });

  testWidgets(
    'the filter sheet applies distance, pay, category, date and SSM (D6, D9, D16)',
    (tester) async {
      final browse = await pumpStudent(
        tester,
        browse: FakeBrowseRepository(
          jobs: [
            browseJob(),
            browseJob(
              id: 'job-2',
              title: 'Event usher',
              category: JobCategoryValue.events,
              businessName: null,
              ssmVerified: false,
              distanceKm: 2.4,
              payRateSen: 1400,
            ),
          ],
        ),
      );
      expect(find.text('2 jobs'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Filters'));
      await tester.tap(find.bySemanticsLabel('Filters'));
      await tester.pumpAndSettle();
      for (final label in [
        '1 km',
        '3 km',
        '5 km',
        '10 km',
        '25 km',
        'Any',
        'RM12+',
        'RM15+',
        'Any day',
        'Today',
        'This week',
        'Pick a date',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Show 2 jobs'), findsOneWidget);

      await tapText(tester, '3 km');
      await tapText(tester, 'RM15+');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Show 1 job'), findsOneWidget);

      await tapText(tester, 'This week');
      await tester.tap(find.byType(Switch));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tapText(tester, 'Show 1 job');

      final filters = browse.requests.last.$2;
      expect(filters.radiusKm, 3);
      expect(filters.minPayRateSen, 1500);
      expect(filters.day, BrowseDay.thisWeek);
      expect(filters.ssmVerifiedOnly, isTrue);
      expect(find.text('Event usher'), findsNothing);
      expect(find.bySemanticsLabel('Filters, 4 on'), findsOneWidget);
      expect(find.text('Within 3 km of you'), findsOneWidget);
    },
  );

  testWidgets('the search box searches job titles (D15)', (tester) async {
    final browse = await pumpStudent(
      tester,
      browse: FakeBrowseRepository(
        jobs: [
          browseJob(),
          browseJob(id: 'job-2', title: 'Maths tutor'),
        ],
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'tutor');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(browse.requests.last.$3, 'tutor');
    expect(find.text('Maths tutor'), findsOneWidget);
    expect(find.text('Weekend café crew'), findsNothing);
  });

  testWidgets(
    'no jobs near the student offers a wider distance; with filters, clearing them',
    (tester) async {
      final browse = await pumpStudent(
        tester,
        browse: FakeBrowseRepository(jobs: [browseJob(distanceKm: 18)]),
      );
      expect(find.text('No jobs near you yet'), findsOneWidget);
      await tapText(tester, 'Show jobs within 25 km');
      expect(browse.requests.last.$2.radiusKm, 25);
      expect(find.text('Weekend café crew'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'nothing like this');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('No jobs match your filters'), findsOneWidget);
      await tapText(tester, 'Clear filters');
      expect(browse.requests.last.$2, const BrowseFilters());
    },
  );

  testWidgets(
    'the job detail shows the badges, the area, the pay and the safety banner (FR-09, D17, D18)',
    (tester) async {
      await pumpStudent(tester);
      await tapText(tester, 'Weekend café crew');

      expect(find.text('Verified poster'), findsOneWidget);
      expect(find.text('SSM verified'), findsOneWidget);
      expect(find.text('Kopi Corner · SS15, Subang Jaya'), findsOneWidget);
      expect(find.text('About 2.1 km away'), findsOneWidget);
      expect(find.text('4 of 4 left'), findsOneWidget);
      expect(find.text('You receive'), findsOneWidget);
      expect(find.text('RM16.00 × 6 hours'), findsOneWidget);
      expect(find.text('Simulated payment (prototype)'), findsOneWidget);
      expect(find.text('Closed-toe shoes'), findsOneWidget);
      expect(find.text(safetyBannerText), findsOneWidget);
      // D17: no bookmark and no "You meet all N".
      expect(find.byIcon(Icons.bookmark_border), findsNothing);
      expect(find.textContaining('You meet'), findsNothing);
    },
  );

  testWidgets('Apply stays locked until the student is verified (D1)', (
    tester,
  ) async {
    await pumpStudent(tester);
    await tapText(tester, 'Weekend café crew');
    expect(
      find.text('Get verified first, then you can apply.'),
      findsOneWidget,
    );
    await tapText(tester, 'Verify to apply');
    expect(find.text('Verify your student status'), findsWidgets);
  });

  testWidgets('a verified student sees Apply, which arrives with FR-10', (
    tester,
  ) async {
    await pumpStudent(
      tester,
      verification: verifiedStudent(),
      browse: FakeBrowseRepository(jobs: [browseJob(canApply: true)]),
    );
    await tapText(tester, 'Weekend café crew');
    expect(find.text('Apply now'), findsOneWidget);
    expect(find.text('Applying opens with the next update.'), findsOneWidget);
    expect(find.text('Verify to apply'), findsNothing);
  });

  group('the date filter in Kuala Lumpur days (D9)', () {
    // Thu 10 Dec 2026, 11:30pm in KL = 15:30 UTC.
    final now = DateTime.utc(2026, 12, 10, 15, 30);

    test('today runs from midnight to midnight in KL', () {
      final (from, before) = const BrowseFilters(day: BrowseDay.today)
          .window(now);
      expect(from, KlTime.instant(2026, 12, 10, 0, 0));
      expect(before, KlTime.instant(2026, 12, 11, 0, 0));
    });

    test('this week runs to the end of Sunday', () {
      final (from, before) = const BrowseFilters(day: BrowseDay.thisWeek)
          .window(now);
      expect(from, KlTime.instant(2026, 12, 10, 0, 0));
      expect(before, KlTime.instant(2026, 12, 14, 0, 0));
    });

    test('a picked date is that one day; any day has no limits', () {
      final (from, before) = BrowseFilters(
        day: BrowseDay.picked,
        pickedDate: DateTime(2026, 12, 25),
      ).window(now);
      expect(from, KlTime.instant(2026, 12, 25, 0, 0));
      expect(before, KlTime.instant(2026, 12, 26, 0, 0));
      expect(const BrowseFilters().window(now), (null, null));
    });

    test('the filter count leaves out the default distance', () {
      expect(const BrowseFilters().activeCount, 0);
      expect(
        const BrowseFilters(radiusKm: 3, ssmVerifiedOnly: true).activeCount,
        2,
      );
    });
  });
}
