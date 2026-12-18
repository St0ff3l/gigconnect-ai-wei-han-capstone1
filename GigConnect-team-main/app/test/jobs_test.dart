import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/auth/session_cubit.dart';
import 'package:gigconnect/core/format/kl_time.dart';
import 'package:gigconnect/core/jobs/job_money.dart';
import 'package:gigconnect/core/router/app_router.dart';
import 'package:gigconnect/core/router/routes.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_jobs_repository.dart';
import 'support/fake_profile_repository.dart';
import 'support/fake_verification_repository.dart';
import 'support/pump_app.dart';

VerificationSummaryDto _verifiedPoster() => fakeSummary([
  fakeItem(VerificationType.identity, status: VerificationItemStatus.approved),
], verified: true);

/// A signed-in poster on the home screen (screen 20).
Future<void> _pumpPoster(
  WidgetTester tester,
  FakeJobsRepository jobs, {
  FakeProfileRepository? profile,
  FakeVerificationRepository? verification,
  bool verified = true,
}) => pumpApp(
  tester,
  repository: FakeAuthRepository()
    ..restoredUser = fakeUser(
      accountType: AccountType.businessPoster,
      fullName: 'Farah Lim',
    ),
  jobs: jobs,
  profile:
      profile ??
      FakeProfileRepository(
        current: fakePosterProfile(businessName: 'Kopi Corner'),
      ),
  verification:
      verification ??
      FakeVerificationRepository(
        current: verified
            ? _verifiedPoster()
            : fakeSummary([fakeItem(VerificationType.identity)]),
      ),
);

Future<void> _tapLabel(WidgetTester tester, Pattern label) async {
  final finder = find.bySemanticsLabel(label);
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// True when the fixed main button with this label can be pressed (UI-02).
bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, label))
        .onPressed !=
    null;

const _toStep2 = 'Next: when and where';
const _toStep3 = 'Next: pay and review';

/// Steps 1 and 2 of "Post a job" with the example of screens 21 and 22, up to the
/// location.
Future<void> _fillBasicsAndWhen(WidgetTester tester) async {
  await enterField(tester, 'Job title', 'Weekend café crew');
  await tapText(tester, 'Food and retail');
  await enterField(
    tester,
    'Description',
    'Weekend breakfast rush, training included.',
  );
  await tester.pump();
  await tapText(tester, _toStep2);

  // The pickers open on tomorrow, 8:00am and 2:00pm; accept them.
  await _tapLabel(tester, RegExp('^Date:'));
  await tapText(tester, 'OK');
  await _tapLabel(tester, RegExp('^Start time:'));
  await tapText(tester, 'OK');
  await _tapLabel(tester, RegExp('^End time:'));
  await tapText(tester, 'OK');
}

void main() {
  test('the preview totals match screen 23 and the API', () {
    final money = JobMoney.of(payRateSen: 1600, paidMinutes: 360);
    expect(money.totalPerWorkerSen, 9600);
    expect(money.platformFeeSen, 960);
    expect(money.posterPaysPerWorkerSen, 10560);
    // Halves round up, as in api/src/modules/jobs/job-money.spec.ts.
    final odd = JobMoney.of(payRateSen: 1625, paidMinutes: 30);
    expect([odd.totalPerWorkerSen, odd.platformFeeSen], [813, 81]);
  });

  test("a student cannot open a poster's screens", () {
    final student = SignedIn(fakeUser());
    final poster = SignedIn(fakeUser(accountType: AccountType.businessPoster));
    expect(sessionRedirect(student, Routes.postJob), Routes.studentHome);
    expect(sessionRedirect(student, Routes.job('x')), Routes.studentHome);
    expect(sessionRedirect(poster, Routes.postJob), isNull);
    expect(sessionRedirect(poster, Routes.editJob('x')), isNull);
  });

  testWidgets('the poster home lists jobs with their status (screen 20)', (
    tester,
  ) async {
    await _pumpPoster(
      tester,
      FakeJobsRepository(
        jobs: [
          fakeJob(),
          fakeJob(id: 'job-2', status: JobStatus.draft, title: 'Event usher'),
        ],
      ),
    );
    expect(find.text('Hi, Farah'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Your jobs'), findsOneWidget);
    // The figures sit in one card on the band.
    expect(find.bySemanticsLabel('Open jobs: 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Spots to fill: 4'), findsOneWidget);
    expect(find.bySemanticsLabel('Drafts: 1'), findsOneWidget);
    // "Open" is the list shown first; the draft is under its own filter.
    expect(find.text('Open · 1'), findsOneWidget);
    expect(find.text('Drafts · 1'), findsOneWidget);
    expect(find.text('Closed · 0'), findsOneWidget);
    expect(find.text('Weekend café crew'), findsOneWidget);
    expect(find.text('Kopi Corner'), findsOneWidget);
    expect(find.text('Sat 21 Nov, 8am–2pm'), findsOneWidget);
    expect(find.text('RM16.00/hr'), findsOneWidget);
    expect(find.text('4 spots'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Event usher'), findsNothing);
    // Verified, so no prompt to verify.
    expect(find.text('Verify to post jobs'), findsNothing);

    await tapText(tester, 'Drafts · 1');
    expect(find.text('Event usher'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Weekend café crew'), findsNothing);
    await tapText(tester, 'Closed · 0');
    expect(find.text('No closed jobs yet.'), findsOneWidget);
  });

  testWidgets('a poster posts a job in three steps (screens 21 to 23)', (
    tester,
  ) async {
    final jobs = FakeJobsRepository();
    await _pumpPoster(tester, jobs);
    // An empty home says what to do first, and shows no figures (UI-06).
    expect(find.text('Post your first job'), findsOneWidget);
    expect(find.text('Your jobs'), findsNothing);
    expect(find.bySemanticsLabel('Open jobs: 0'), findsNothing);
    await tapText(tester, 'Post a job');

    // Step 1: the step is named, and the button waits until it is filled in.
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('The basics'), findsOneWidget);
    expect(_enabled(tester, _toStep2), isFalse);
    // Long-term is shown but cannot be chosen yet (leader decision D11).
    expect(find.bySemanticsLabel('Long-term, coming soon'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);

    // What is typed is checked when the button is pressed.
    await enterField(tester, 'Job title', 'Hi');
    await tapText(tester, 'Events');
    await enterField(tester, 'Description', 'Short');
    await tester.pump();
    await tapText(tester, _toStep2);
    expect(find.text('Give the job a title.'), findsOneWidget);
    expect(
      find.text('Describe the work in a sentence or two.'),
      findsOneWidget,
    );

    await _fillBasicsAndWhen(tester);
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.text('When and where'), findsOneWidget);
    expect(find.text('8:00am'), findsOneWidget);
    expect(find.text('2:00pm'), findsOneWidget);
    expect(find.text('6-hour shift'), findsOneWidget);

    // The location has to be picked from the search results.
    expect(_enabled(tester, _toStep3), isFalse);
    await enterField(tester, 'Location', 'Kopi Corner');
    await _tapLabel(tester, 'Search');
    expect(jobs.placeSearches, ['Kopi Corner']);
    expect(
      find.text('Search results © OpenStreetMap contributors'),
      findsOneWidget,
    );
    await _tapLabel(tester, 'Kopi Corner, SS15, Subang Jaya, Selangor');
    // The chosen place is a card with its name, the address and "Change".
    expect(find.text('Kopi Corner'), findsOneWidget);
    expect(find.text('SS15, Subang Jaya, Selangor'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await _tapLabel(tester, 'One spot more');
    }
    expect(find.text('4 spots'), findsOneWidget);
    expect(find.text('Up to 10 per job'), findsOneWidget);
    await tapText(tester, _toStep3);

    // Step 3: the hours start as the length of the shift, and the totals follow the rate.
    expect(find.text('Pay and review'), findsOneWidget);
    expect(_enabled(tester, 'Post job'), isFalse);
    await enterField(tester, 'Pay rate', '3');
    await tester.pump();
    await tapText(tester, 'Post job');
    expect(find.text('Enter RM5 to RM200 per hour.'), findsOneWidget);
    expect(jobs.lastInput, isNull);

    await enterField(tester, 'Pay rate', '16');
    await tester.pump();
    // The error goes once the field is changed.
    expect(find.text('Enter RM5 to RM200 per hour.'), findsNothing);
    // One receipt: the lines, then the total, then the most the job can cost.
    expect(find.text('Worker receives'), findsOneWidget);
    expect(find.text('RM16.00 × 6 hours'), findsOneWidget);
    expect(find.text('RM96.00'), findsOneWidget);
    expect(find.text('RM9.60'), findsOneWidget);
    expect(find.text('RM105.60'), findsOneWidget);
    expect(
      find.text('Up to RM422.40 if all 4 spots are filled.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'You pay when you accept a worker. GigConnect holds it until you approve the work.',
      ),
      findsOneWidget,
    );
    expect(find.text('Simulated payment (prototype)'), findsOneWidget);
    expect(find.text('Student ID verified'), findsOneWidget);

    await tapText(tester, 'Add a requirement');
    await enterField(tester, 'Add a requirement', 'Closed-toe shoes');
    await tapText(tester, 'Add');
    expect(find.text('Closed-toe shoes'), findsOneWidget);
    await tapText(tester, 'Post job');

    final sent = jobs.lastInput!;
    expect(sent.title, 'Weekend café crew');
    expect(sent.type, JobType.shortTerm);
    expect(sent.category, JobCategory.foodAndRetail);
    expect(sent.spotsTotal, 4);
    expect(sent.payRateSen, 1600);
    expect(sent.paidMinutes, 360);
    expect(sent.requirements, ['Closed-toe shoes']);
    expect(sent.locationName, 'Kopi Corner, SS15, Subang Jaya, Selangor');
    // 8:00am to 2:00pm Kuala Lumpur time, sent as UTC.
    expect(KlTime.time(sent.startsAt), '8:00am');
    expect(sent.startsAt.isUtc, isTrue);
    expect(sent.endsAt.difference(sent.startsAt), const Duration(hours: 6));
    expect(jobs.calls, ['publish']);

    // Back on the home screen, with the job in the list.
    expect(find.text('Your job is posted.'), findsOneWidget);
    expect(find.text('Weekend café crew'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    await _tapLabel(tester, 'Dismiss');
    expect(find.text('Your job is posted.'), findsNothing);
  });

  testWidgets('an unverified poster keeps the job as a draft (BR-02)', (
    tester,
  ) async {
    final jobs = FakeJobsRepository()
      ..publishFailure = const ApiFailure(
        code: 'VERIFICATION_REQUIRED',
        message: 'Verify your identity before you post a job. Your job is saved as a draft.',
      );
    await _pumpPoster(tester, jobs, verified: false);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('Verify to post jobs'), findsOneWidget);
    expect(find.text('You can save drafts until then.'), findsOneWidget);

    await tapText(tester, 'Post a job');
    await _fillBasicsAndWhen(tester);
    await enterField(tester, 'Location', 'Kopi Corner');
    await _tapLabel(tester, 'Search');
    await _tapLabel(tester, 'Kopi Corner, SS15, Subang Jaya, Selangor');
    await tapText(tester, _toStep3);
    await enterField(tester, 'Pay rate', '16');
    await tester.pump();
    await tapText(tester, 'Post job');

    expect(find.text('Saved as a draft'), findsOneWidget);
    expect(jobs.jobs.single.status, JobStatus.draft);
    await tapText(tester, 'Verify my identity');
    expect(find.text('Verify your identity'), findsOneWidget);
  });

  testWidgets('"Back to home" after a draft shows the draft', (tester) async {
    final jobs = FakeJobsRepository()
      ..publishFailure = const ApiFailure(
        code: 'VERIFICATION_REQUIRED',
        message: 'Verify your identity before you post a job. Your job is saved as a draft.',
      );
    await _pumpPoster(tester, jobs, verified: false);
    await tapText(tester, 'Post a job');
    await _fillBasicsAndWhen(tester);
    await enterField(tester, 'Location', 'Kopi Corner');
    await _tapLabel(tester, 'Search');
    await _tapLabel(tester, 'Kopi Corner, SS15, Subang Jaya, Selangor');
    await tapText(tester, _toStep3);
    await enterField(tester, 'Pay rate', '16');
    await tester.pump();
    await tapText(tester, 'Post job');
    await tapText(tester, 'Back to home');

    expect(find.text('Post your first job'), findsNothing);
    expect(find.text('Drafts · 1'), findsOneWidget);
    expect(find.text('Weekend café crew'), findsOneWidget);
    // No tiles of zeros (UI-06): the figures wait for an open job.
    expect(find.bySemanticsLabel('Drafts: 1'), findsNothing);
  });

  testWidgets('the home reloads when another screen goes back to it', (
    tester,
  ) async {
    final verification = FakeVerificationRepository(
      current: fakeSummary([fakeItem(VerificationType.identity)]),
    );
    await _pumpPoster(tester, FakeJobsRepository(), verification: verification);
    expect(find.text('Not verified'), findsOneWidget);

    await tapText(tester, 'Verify');
    expect(find.text('Verify your identity'), findsOneWidget);
    // The check passes while the poster is on the verification screen.
    verification.current = _verifiedPoster();
    await _tapLabel(tester, 'Back');

    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Verify to post jobs'), findsNothing);
  });

  testWidgets('"Use my address" fills the location from the profile', (
    tester,
  ) async {
    await _pumpPoster(
      tester,
      FakeJobsRepository(),
      profile: FakeProfileRepository(
        current: fakePosterProfile(
          businessName: 'Kopi Corner',
          addressName: 'Kopi Corner, Jalan SS 15/4, Subang Jaya',
        ),
      ),
    );
    await tapText(tester, 'Post a job');
    await _fillBasicsAndWhen(tester);
    await tapText(tester, 'Use my saved address');
    expect(find.text('Kopi Corner'), findsOneWidget);
    expect(find.text('Jalan SS 15/4, Subang Jaya'), findsOneWidget);
    await tapText(tester, _toStep3);
    expect(find.text('Pay rate'), findsOneWidget);
  });

  testWidgets('a poster posts a draft, then cancels the open job', (
    tester,
  ) async {
    final jobs = FakeJobsRepository(jobs: [fakeJob(status: JobStatus.draft)]);
    await _pumpPoster(tester, jobs);
    await tapText(tester, 'Weekend café crew');

    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Sat, 21 Nov 2026'), findsOneWidget);
    expect(find.text('8:00am – 2:00pm · 6 hours'), findsOneWidget);
    expect(find.text('Kopi Corner'), findsOneWidget);
    expect(find.text('SS15, Subang Jaya, Selangor'), findsOneWidget);
    // The total leads the money card; the lines say how it is made up.
    expect(find.text('You pay per worker'), findsOneWidget);
    expect(find.text('RM105.60'), findsOneWidget);
    expect(find.text('Worker receives'), findsOneWidget);
    expect(find.text('RM16.00 × 6 hours'), findsOneWidget);
    expect(find.text('RM96.00'), findsOneWidget);
    expect(find.text('Simulated payment (prototype)'), findsOneWidget);
    expect(find.text('BM + English'), findsOneWidget);
    // A draft is edited from the bar, because its main button posts it.
    expect(find.bySemanticsLabel('Edit job'), findsOneWidget);

    await tapText(tester, 'Post job');
    expect(jobs.calls, ['publish']);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Delete draft'), findsNothing);

    // Cancelling asks first.
    await tapText(tester, 'Cancel job');
    expect(find.text('Cancel this job?'), findsOneWidget);
    await tapText(tester, 'Keep it');
    expect(jobs.calls, ['publish']);
    await tapText(tester, 'Cancel job');
    await tester.tap(find.widgetWithText(TextButton, 'Cancel job'));
    await tester.pumpAndSettle();
    expect(jobs.calls, ['publish', 'cancel']);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Edit job'), findsNothing);
  });

  testWidgets('a draft can be deleted, and an open job edited', (tester) async {
    final jobs = FakeJobsRepository(
      jobs: [
        fakeJob(
          // In two days, so the edited job still starts more than 2 hours from now; at
          // 8am in Kuala Lumpur, so the 6-hour shift ends on the same day whenever the
          // test runs (the form cannot take a shift past midnight).
          startsAt: DateTime.utc(
            DateTime.now().toUtc().year,
            DateTime.now().toUtc().month,
            DateTime.now().toUtc().day + 2,
          ),
        ),
        fakeJob(id: 'job-2', status: JobStatus.draft, title: 'Event usher'),
      ],
    );
    await _pumpPoster(tester, jobs);

    await tapText(tester, 'Drafts · 1');
    await tapText(tester, 'Event usher');
    await tapText(tester, 'Delete draft');
    await tester.tap(find.widgetWithText(TextButton, 'Delete draft'));
    await tester.pumpAndSettle();
    expect(jobs.calls, ['deleteDraft']);
    expect(find.text('Your jobs'), findsOneWidget);
    expect(find.text('Event usher'), findsNothing);
    expect(find.text('No drafts.'), findsOneWidget);

    await tapText(tester, 'Open · 1');
    await tapText(tester, 'Weekend café crew');
    await tapText(tester, 'Edit job');
    expect(find.text('Edit job'), findsOneWidget);
    await enterField(tester, 'Job title', 'Weekend café crew (morning)');
    await tester.pump();
    await tapText(tester, _toStep2);
    await tapText(tester, _toStep3);
    // The saved values are filled in; an open job is saved, not posted again.
    expect(find.text('Post job'), findsNothing);
    await tapText(tester, 'Save changes');
    expect(jobs.lastInput?.title, 'Weekend café crew (morning)');
    expect(jobs.lastInput?.payRateSen, 1600);
    expect(jobs.calls, ['deleteDraft']);
    expect(find.text('Weekend café crew (morning)'), findsOneWidget);
  });

  testWidgets("a poster saves an address on the profile for later jobs", (
    tester,
  ) async {
    final profile = FakeProfileRepository(
      current: fakePosterProfile(businessName: 'Kopi Corner'),
    );
    await _pumpPoster(tester, FakeJobsRepository(), profile: profile);
    await tester.tap(find.bySemanticsLabel('Me'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Edit profile');

    await enterField(tester, 'Address (optional)', 'Jalan SS 15/4');
    await _tapLabel(tester, 'Search');
    await _tapLabel(tester, 'Jalan SS 15/4, SS15, Subang Jaya, Selangor');
    await tapText(tester, 'Save');
    expect(
      profile.lastUpdate?.address?.name,
      'Jalan SS 15/4, SS15, Subang Jaya, Selangor',
    );
    expect(profile.lastUpdate?.address?.latitude, 3.0757);
  });
}
