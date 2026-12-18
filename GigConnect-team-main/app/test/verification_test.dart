import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/auth/session_cubit.dart';
import 'package:gigconnect/core/router/app_router.dart';
import 'package:gigconnect/core/router/routes.dart';
import 'package:gigconnect/core/theme/app_theme.dart';
import 'package:gigconnect/core/media/photo_picker.dart';
import 'package:gigconnect/core/verification/verification_repository.dart';
import 'package:gigconnect/features/verification/compliance_confirm_page.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_profile_repository.dart';
import 'support/fake_verification_repository.dart';
import 'support/pump_app.dart';

const _rejectedChecks = [
  VerificationCheckDto(
    check: VerificationCheckName.photoClear,
    result: VerificationCheckResult.failed,
  ),
  VerificationCheckDto(
    check: VerificationCheckName.nameMatches,
    result: VerificationCheckResult.passed,
  ),
  VerificationCheckDto(
    check: VerificationCheckName.idCurrent,
    result: VerificationCheckResult.notChecked,
  ),
];

VerificationSummaryDto _rejectedStudent({
  int attemptsLeft = 2,
  bool canRequestHumanReview = false,
}) => fakeSummary([
  fakeItem(
    VerificationType.studentId,
    status: VerificationItemStatus.rejected,
    reason: 'The photo was blurry, so the expiry date could not be read.',
    checks: _rejectedChecks,
    attemptsLeft: attemptsLeft,
    canRequestHumanReview: canRequestHumanReview,
  ),
  fakeItem(VerificationType.identity, status: VerificationItemStatus.approved),
]);

Future<void> _pumpSignedIn(
  WidgetTester tester,
  FakeVerificationRepository verification, {
  AccountType accountType = AccountType.localStudent,
  FakePhotoPicker? photoPicker,
}) async {
  final poster =
      accountType == AccountType.individualPoster ||
      accountType == AccountType.businessPoster;
  await pumpApp(
    tester,
    repository: FakeAuthRepository()
      ..restoredUser = fakeUser(accountType: accountType),
    verification: verification,
    profile: poster
        ? FakeProfileRepository(current: fakePosterProfile())
        : null,
    photoPicker: photoPicker,
  );
  if (poster) {
    // A poster's home has no shortcut once verified: go through the Me tab.
    await tester.tap(find.bySemanticsLabel('Me'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Verification');
  } else {
    // The student home's "Get ready to apply" checklist (browse-jobs minutes D1).
    await tapText(tester, 'Verify now');
  }
}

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

const _consent =
    'I agree that GigConnect compares my selfie with the photo on my ID to verify me.';

void main() {
  group('router rules', () {
    final local = SignedIn(fakeUser());
    final international = SignedIn(
      fakeUser(accountType: AccountType.internationalStudent),
    );

    test('sign-up leads to verification (screens 04 and 19)', () {
      expect(sessionRedirect(local, Routes.verifyEmail), Routes.verification);
      expect(
        sessionRedirect(
          SignedIn(fakeUser(accountType: AccountType.individualPoster)),
          Routes.signUpPoster,
        ),
        Routes.verification,
      );
      // Logging in later goes home; verification stays one tap away.
      expect(sessionRedirect(local, Routes.logIn), Routes.studentHome);
    });

    test("the international office's link opens without an account", () {
      expect(sessionRedirect(const SignedOut(), Routes.compliance), isNull);
      expect(
        sessionRedirect(const SessionUnknown(), Routes.compliance),
        isNull,
      );
      expect(sessionRedirect(local, Routes.compliance), isNull);
    });

    test('only international students see the status screen (FR-05)', () {
      expect(sessionRedirect(international, Routes.verificationStatus), isNull);
      expect(
        sessionRedirect(local, Routes.verificationStatus),
        Routes.studentHome,
      );
    });

    test('only posters see the SSM screen (FR-04)', () {
      expect(
        sessionRedirect(
          SignedIn(fakeUser(accountType: AccountType.businessPoster)),
          Routes.verificationSsm,
        ),
        isNull,
      );
      expect(
        sessionRedirect(local, Routes.verificationSsm),
        Routes.studentHome,
      );
    });
  });

  testWidgets('a new poster goes from sign-up to verification (screen 19)', (
    tester,
  ) async {
    await pumpApp(
      tester,
      verification: FakeVerificationRepository(
        current: fakeSummary([fakeItem(VerificationType.identity)]),
      ),
    );
    await tapText(tester, 'Get started');
    await tapText(tester, 'Job poster');
    await tapText(tester, 'Continue');
    await enterField(tester, 'Full name', 'Farah Lim');
    await enterField(tester, 'Email', 'farah@example.my');
    await enterField(tester, 'Phone', '+60 12 888 4421');
    await enterField(tester, 'Password', 'correct-horse');
    await tapText(tester, 'I agree to the terms and privacy policy.');
    await tapText(tester, 'Create account');

    expect(find.text('Verify your identity'), findsOneWidget);
    expect(find.text('ID card'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    // The poster's home (screen 20), with nothing posted yet.
    expect(find.text('Post your first job'), findsOneWidget);
  });

  testWidgets(
    'a student uploads a card and a selfie, agrees, and is verified',
    (tester) async {
      final picker = FakePhotoPicker();
      final verification = FakeVerificationRepository()
        ..afterSubmit = fakeSummary([
          fakeItem(
            VerificationType.studentId,
            status: VerificationItemStatus.approved,
          ),
          fakeItem(
            VerificationType.identity,
            status: VerificationItemStatus.approved,
          ),
        ], verified: true);
      await _pumpSignedIn(tester, verification, photoPicker: picker);
      expect(find.text('Verify your student status'), findsOneWidget);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(
        find.text(
          'We check this before you can apply. Your ID photos are deleted 30 days after the check.',
        ),
        findsOneWidget,
      );

      // The button waits for both photos and the consent (UI-02).
      expect(find.text('0 of 2 added'), findsOneWidget);
      expect(_enabled(tester, 'Submit for verification'), isFalse);
      await tapText(tester, _consent);
      expect(_enabled(tester, 'Submit for verification'), isFalse);

      await _tapLabel(tester, 'Add Student ID card');
      await tapText(tester, 'Choose from library');
      expect(find.text('1 of 2 added'), findsOneWidget);
      await _tapLabel(tester, 'Add Selfie');
      await tapText(tester, 'Take a photo');
      expect(picker.sources, [PhotoSource.library, PhotoSource.camera]);
      expect(verification.uploaded, [
        DocumentKind.studentIdCard,
        DocumentKind.selfie,
      ]);
      expect(find.text('Uploaded'), findsNWidgets(2));
      expect(find.text('2 of 2 added'), findsOneWidget);
      expect(find.bySemanticsLabel('Change Selfie'), findsOneWidget);

      await tapText(tester, 'Submit for verification');
      expect(verification.submitted, (
        idDocumentId: 'doc-STUDENT_ID_CARD',
        selfieDocumentId: 'doc-SELFIE',
      ));
      expect(find.text("You're verified"), findsOneWidget);
      expect(find.text('You can apply for gigs.'), findsOneWidget);
      expect(find.text('Verified'), findsNWidgets(2));
      expect(find.text('Submit for verification'), findsNothing);

      await tapText(tester, 'Go to home');
      expect(find.text('Hi, Aisyah'), findsOneWidget);
    },
  );

  testWidgets(
    'a rejected try shows why and how many tries are left (screen 31)',
    (tester) async {
      await _pumpSignedIn(
        tester,
        FakeVerificationRepository(current: _rejectedStudent()),
      );
      expect(find.text("We couldn't verify your ID"), findsOneWidget);
      expect(
        find.text(
          'The photo was blurry, so the expiry date could not be read.',
        ),
        findsOneWidget,
      );
      for (final text in [
        'Photo is clear',
        'Failed',
        'Name matches',
        'Passed',
        'ID is current',
        'Could not check',
        '2 of 3 tries left',
        // The ID photo failed, so the tips are for the ID photo.
        'For a better ID photo',
      ]) {
        expect(find.text(text), findsOneWidget);
      }

      await tapText(tester, 'Retake photos');
      expect(find.text('Verify your student status'), findsOneWidget);
      expect(find.text('Submit for verification'), findsOneWidget);
    },
  );

  testWidgets('a selfie that does not match gets selfie tips (UI-13)', (
    tester,
  ) async {
    await _pumpSignedIn(
      tester,
      FakeVerificationRepository(
        current: fakeSummary([
          fakeItem(
            VerificationType.identity,
            status: VerificationItemStatus.rejected,
            reason: 'Your selfie did not match the photo on your ID.',
            checks: const [
              VerificationCheckDto(
                check: VerificationCheckName.photoClear,
                result: VerificationCheckResult.passed,
              ),
              VerificationCheckDto(
                check: VerificationCheckName.faceMatches,
                result: VerificationCheckResult.failed,
              ),
            ],
            attemptsLeft: 1,
          ),
        ]),
      ),
      accountType: AccountType.individualPoster,
    );
    expect(find.text("We couldn't verify your identity"), findsOneWidget);
    expect(find.text('Selfie matches your ID'), findsOneWidget);
    expect(find.text('For a better selfie'), findsOneWidget);
    expect(find.text('Face a window or a light'), findsOneWidget);
    expect(find.text('1 of 3 tries left'), findsOneWidget);
    expect(
      find.text('Your account stays unverified, so you cannot post a job yet.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'after the third rejection the student can ask for a human review',
    (tester) async {
      final verification =
          FakeVerificationRepository(
              current: _rejectedStudent(
                attemptsLeft: 0,
                canRequestHumanReview: true,
              ),
            )
            ..afterHumanReview = fakeSummary([
              fakeItem(
                VerificationType.studentId,
                status: VerificationItemStatus.inReview,
                attemptsLeft: 0,
                waitingOn: VerificationReviewer.admin,
              ),
              fakeItem(
                VerificationType.identity,
                status: VerificationItemStatus.approved,
              ),
            ]);
      await _pumpSignedIn(tester, verification);
      expect(find.text('Retake photos'), findsNothing);
      // No tries left, so no tips for a next try.
      expect(find.text('For a better ID photo'), findsNothing);

      await tapText(tester, 'Ask for a human review');
      expect(verification.humanReviewFor, VerificationType.studentId);
      // The headline, and a chip on each photo.
      expect(find.text('In review'), findsNWidgets(3));
      expect(
        find.text(
          'A person on our team is checking your photos. We will tell you when it is done.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'a business poster adds an SSM number on its own screen (screen 19)',
    (tester) async {
      final verification =
          FakeVerificationRepository(
              current: fakeSummary([
                fakeItem(
                  VerificationType.identity,
                  status: VerificationItemStatus.approved,
                ),
                fakeItem(VerificationType.ssm, isRequired: false),
              ], verified: true),
            )
            ..afterSsm = fakeSummary([
              fakeItem(
                VerificationType.identity,
                status: VerificationItemStatus.approved,
              ),
              fakeItem(
                VerificationType.ssm,
                isRequired: false,
                status: VerificationItemStatus.inReview,
                waitingOn: VerificationReviewer.admin,
              ),
            ], verified: true);
      await _pumpSignedIn(
        tester,
        verification,
        accountType: AccountType.businessPoster,
      );
      expect(find.text("You're verified"), findsOneWidget);
      expect(find.text('You can post jobs now.'), findsOneWidget);
      expect(find.text('Post a job'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);
      expect(
        find.text('Show students you are a registered business.'),
        findsOneWidget,
      );
      // Identity is done, so no selfie consent is asked again.
      expect(find.textContaining('compares my selfie'), findsNothing);

      // The number and the certificate are on their own screen.
      await tapText(tester, 'SSM verified badge');
      expect(find.text('SSM number'), findsOneWidget);
      expect(_enabled(tester, 'Submit SSM details'), isFalse);
      await enterField(tester, 'SSM number', '12345');
      await tester.pump();
      expect(_enabled(tester, 'Submit SSM details'), isFalse);

      await _tapLabel(tester, 'Add SSM certificate');
      await tapText(tester, 'Choose from library');
      await tapText(tester, 'Submit SSM details');
      expect(find.text('Enter the 12-digit SSM number.'), findsOneWidget);
      expect(verification.submittedSsmNumber, isNull);

      await enterField(tester, 'SSM number', '202301012345');
      // The error fades out.
      await tester.pumpAndSettle();
      expect(find.text('Enter the 12-digit SSM number.'), findsNothing);
      await tapText(tester, 'Submit SSM details');
      expect(verification.submittedSsmNumber, '202301012345');

      // Back on the verification screen, the row shows the state and opens nothing.
      expect(find.text("You're verified"), findsOneWidget);
      expect(find.text('We are checking your SSM details.'), findsOneWidget);
      expect(find.text('In review'), findsOneWidget);
      expect(find.text('SSM number'), findsNothing);
    },
  );

  testWidgets(
    'an international student goes on to the status screen (screen 05)',
    (tester) async {
      final verification =
          FakeVerificationRepository(
              current: fakeSummary([
                fakeItem(VerificationType.studentId),
                fakeItem(VerificationType.identity),
                fakeItem(VerificationType.intlCompliance, attemptsLeft: 0),
              ]),
            )
            ..afterSubmit = fakeSummary([
              fakeItem(
                VerificationType.studentId,
                status: VerificationItemStatus.approved,
              ),
              fakeItem(
                VerificationType.identity,
                status: VerificationItemStatus.approved,
              ),
              fakeItem(
                VerificationType.intlCompliance,
                status: VerificationItemStatus.inReview,
                attemptsLeft: 0,
                waitingOn: VerificationReviewer.university,
              ),
            ]);
      await _pumpSignedIn(
        tester,
        verification,
        accountType: AccountType.internationalStudent,
      );
      await _tapLabel(tester, 'Add Student ID card');
      await tapText(tester, 'Choose from library');
      await _tapLabel(tester, 'Add Selfie');
      await tapText(tester, 'Choose from library');
      await tapText(tester, _consent);
      await tapText(tester, 'Submit for verification');

      expect(find.text('Your status'), findsOneWidget);
      expect(find.text('Documents uploaded'), findsOneWidget);
      expect(find.text('University verification'), findsOneWidget);
      expect(find.text('Done'), findsNWidgets(2));
      // The headline, and the chip on the step in progress.
      expect(find.text('In review'), findsNWidgets(2));
      expect(find.text('Pending'), findsOneWidget);
      expect(
        find.text(
          'We are waiting for your university. You do not need to do anything.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          "We emailed your university's international office. They have up to 14 days to confirm you can take part-time work.",
        ),
        findsOneWidget,
      );
      expect(find.text('While you wait'), findsOneWidget);
      expect(find.text('Build your profile'), findsOneWidget);
    },
  );

  group("the international office's page (FR-05)", () {
    Future<void> pumpPage(
      WidgetTester tester,
      FakeVerificationRepository verification,
    ) async {
      await tester.pumpWidget(
        RepositoryProvider<VerificationRepository>.value(
          value: verification,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: const ComplianceConfirmPage(token: 'a-one-time-token'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the student and records the answer', (tester) async {
      final verification = FakeVerificationRepository();
      await pumpPage(tester, verification);
      expect(find.text('Wei Chen'), findsOneWidget);
      expect(find.text("Taylor's University"), findsOneWidget);
      expect(find.text('wei@sd.taylors.edu.my'), findsOneWidget);
      expect(
        find.text('Can this student take part-time work?'),
        findsOneWidget,
      );
      expect(
        find.text(
          'You can answer once. The link stops working on Mon, 30 Nov 2026.',
        ),
        findsOneWidget,
      );

      await tapText(tester, 'No, cannot confirm');
      expect(verification.complianceDecision, ComplianceDecision.cannotConfirm);
      expect(find.text('Thank you'), findsOneWidget);
      expect(find.textContaining('cannot confirm'), findsOneWidget);
      expect(find.text('Yes, confirm'), findsNothing);
    });

    testWidgets('says so when the link was used or has expired', (
      tester,
    ) async {
      await pumpPage(
        tester,
        FakeVerificationRepository()
          ..complianceFailure = const ApiFailure(
            code: 'COMPLIANCE_LINK_INVALID',
            message: 'This link has expired or was already used.',
          ),
      );
      expect(
        find.text('This link has expired or was already used.'),
        findsOneWidget,
      );
      expect(find.text('Yes, confirm'), findsNothing);
    });
  });
}
