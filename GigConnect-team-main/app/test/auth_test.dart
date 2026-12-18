import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/auth/auth_failure.dart';
import 'package:gigconnect/core/auth/session_cubit.dart';
import 'package:gigconnect/core/router/app_router.dart';
import 'package:gigconnect/core/router/routes.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

void main() {
  group('router rules', () {
    final student = SignedIn(fakeUser());
    final poster = SignedIn(fakeUser(accountType: AccountType.businessPoster));
    final unconfirmed = SignedIn(fakeUser(needsEmailVerification: true));

    test('signed-out users stay on public screens', () {
      expect(sessionRedirect(const SignedOut(), Routes.logIn), isNull);
      expect(
        sessionRedirect(const SignedOut(), Routes.studentHome),
        Routes.welcome,
      );
    });

    test('a student who has not confirmed the email can only confirm it', () {
      expect(
        sessionRedirect(unconfirmed, Routes.studentHome),
        Routes.verifyEmail,
      );
      expect(sessionRedirect(unconfirmed, Routes.verifyEmail), isNull);
    });

    test('signed-in users go to their own home', () {
      expect(sessionRedirect(student, Routes.logIn), Routes.studentHome);
      expect(sessionRedirect(poster, Routes.welcome), Routes.posterHome);
      expect(sessionRedirect(poster, Routes.studentHome), Routes.posterHome);
    });
  });

  testWidgets('a saved session opens straight on the home screen', (
    tester,
  ) async {
    await pumpApp(
      tester,
      repository: FakeAuthRepository()..restoredUser = fakeUser(),
    );
    expect(find.text('Hi, Aisyah'), findsOneWidget);
  });

  testWidgets('student sign-up checks the form, then asks for the email code', (
    tester,
  ) async {
    final repo = await pumpApp(tester);
    await tapText(tester, 'Get started');
    await tapText(tester, 'Continue');

    await tapText(tester, 'Create account');
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Choose your university.'), findsOneWidget);
    expect(
      find.text('Agree to the terms and privacy policy to continue.'),
      findsOneWidget,
    );

    await enterField(tester, 'Full name', 'Aisyah Rahman');
    await tester.tap(find.text('Choose your university'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Taylor's University").last);
    await tester.pumpAndSettle();
    await enterField(tester, 'University email', 'aisyah@sd.taylors.edu.my');
    await enterField(tester, 'Phone', '+60 12 345 6789');
    await enterField(tester, 'Password', 'correct-horse');
    await tapText(tester, "I'm an international student.");
    await tapText(tester, 'I agree to the terms and privacy policy.');
    await tapText(tester, 'Create account');

    expect(repo.lastStudentSignUp?.universityId, 'taylors');
    expect(repo.lastStudentSignUp?.isInternational, isTrue);
    expect(find.text('Confirm your email'), findsOneWidget);

    await enterField(tester, 'Code', '123456');
    await tapText(tester, 'Confirm');
    // The next sign-up step is verification (screen 04).
    expect(find.text('Verify your student status'), findsOneWidget);
  });

  testWidgets('a wrong email code shows the API message on the field', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..restoredUser = fakeUser(needsEmailVerification: true)
      ..verifyFailure = const AuthFailure(
        code: 'INVALID_CODE',
        message: 'That code is not right. Check it and try again.',
      );
    await pumpApp(tester, repository: repo);
    await enterField(tester, 'Code', '000000');
    await tapText(tester, 'Confirm');
    expect(
      find.text('That code is not right. Check it and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('wrong password shows the attempts left (screen 30b)', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..logInFailure = const AuthFailure(
        code: 'INVALID_CREDENTIALS',
        message: 'Email or password is incorrect.',
        attemptsLeft: 4,
      );
    await pumpApp(tester, repository: repo);
    await tapText(tester, 'I have an account');
    await enterField(tester, 'Email', 'aisyah@sd.taylors.edu.my');
    await enterField(tester, 'Password', 'wrong-password');
    await tapText(tester, 'Log in');
    expect(
      find.text(
        'Email or password is incorrect. You have 4 attempts left before a 15-minute lock.',
      ),
      findsOneWidget,
    );

    repo.logInFailure = const AuthFailure(
      code: 'LOGIN_LOCKED',
      message: 'Too many attempts. Try again in 15 minutes.',
    );
    await tapText(tester, 'Log in');
    expect(
      find.text('Too many attempts. Try again in 15 minutes.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'forgot password: email, then code and new password, then log in',
    (tester) async {
      final repo = await pumpApp(tester);
      await tapText(tester, 'I have an account');
      await tapText(tester, 'Forgot password?');

      await enterField(tester, 'Email', 'aisyah@sd.taylors.edu.my');
      await tapText(tester, 'Send code');
      expect(repo.calls, contains('forgotPassword'));

      await enterField(tester, 'Code', '654321');
      await enterField(tester, 'New password', 'a-new-password');
      await tapText(tester, 'Reset password');
      expect(repo.lastResetCode, '654321');
      expect(
        find.text('Password changed. Log in with your new password.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('log out returns to welcome', (tester) async {
    final repo = await pumpApp(
      tester,
      repository: FakeAuthRepository()..restoredUser = fakeUser(),
    );
    // Log out is a row on the Me tab.
    await tester.tap(find.bySemanticsLabel('Me'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Log out');
    expect(repo.calls, contains('logOut'));
    expect(find.text('Gigs that fit your week.'), findsOneWidget);
  });
}
