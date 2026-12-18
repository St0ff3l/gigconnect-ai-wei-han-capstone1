import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/auth/session_cubit.dart';
import 'package:gigconnect/core/router/app_router.dart';
import 'package:gigconnect/core/router/routes.dart';
import 'package:gigconnect/core/widgets/gc_avatar.dart';
import 'package:gigconnect/features/profile/profile_assistant_page.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_profile_repository.dart';
import 'support/fake_verification_repository.dart';
import 'support/pump_app.dart';

VerificationSummaryDto _verifiedStudent() => fakeSummary([
  fakeItem(VerificationType.studentId, status: VerificationItemStatus.approved),
  fakeItem(VerificationType.identity, status: VerificationItemStatus.approved),
], verified: true);

/// Opens the Me tab for a signed-in user.
Future<FakeAuthRepository> _pumpMe(
  WidgetTester tester,
  FakeProfileRepository profile, {
  AccountType accountType = AccountType.localStudent,
  FakeVerificationRepository? verification,
  String fullName = 'Aisyah Rahman',
}) async {
  final auth = await pumpApp(
    tester,
    repository: FakeAuthRepository()
      ..restoredUser = fakeUser(accountType: accountType, fullName: fullName),
    profile: profile,
    verification: verification,
  );
  await tester.tap(find.bySemanticsLabel('Me'));
  await tester.pumpAndSettle();
  return auth;
}

Future<void> _say(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.bySemanticsLabel('Send'));
  await tester.pumpAndSettle();
}

void main() {
  test('initials come from the first two words of the name', () {
    expect(GcAvatar.initialsOf('Aisyah Rahman'), 'AR');
    expect(GcAvatar.initialsOf('  kopi   corner sdn bhd '), 'KC');
    expect(GcAvatar.initialsOf('Farah'), 'F');
  });

  test('the AI profile chat route is for students (D9)', () {
    final poster = SignedIn(fakeUser(accountType: AccountType.businessPoster));
    expect(sessionRedirect(poster, Routes.profileAssistant), Routes.posterHome);
    expect(
      sessionRedirect(SignedIn(fakeUser()), Routes.profileAssistant),
      isNull,
    );
    expect(sessionRedirect(poster, Routes.me), isNull);
  });

  testWidgets(
    "a student's profile shows skills, verification and the AI row (screen 17)",
    (tester) async {
      await _pumpMe(
        tester,
        FakeProfileRepository(
          current: fakeProfile(
            skills: fakeSkills.sublist(0, 2),
            about: 'Second-year design student.',
          ),
        ),
        verification: FakeVerificationRepository(current: _verifiedStudent()),
      );
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Aisyah Rahman'), findsOneWidget);
      expect(find.text("Taylor's University"), findsOneWidget);
      expect(find.text('Barista'), findsOneWidget);
      expect(find.text('Customer service'), findsOneWidget);
      expect(find.text('Second-year design student.'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Photo of Aisyah Rahman, verified'),
        findsOneWidget,
      );
      expect(find.text('Build my profile with AI'), findsOneWidget);
      // No reviews or gigs exist yet, so the three tiles show a dash, not made-up numbers.
      expect(find.text('–'), findsNWidgets(3));

      await tapText(tester, 'Verification');
      expect(find.text("You're verified"), findsOneWidget);
    },
  );

  testWidgets('a student edits skills and "About me"', (tester) async {
    final profile = FakeProfileRepository(
      current: fakeProfile(skills: [fakeSkills.first]),
    );
    final auth = await _pumpMe(tester, profile);
    expect(find.text('Not verified yet'), findsOneWidget);

    await tapText(tester, 'Edit profile');
    expect(find.text('Skills (1 of 10)'), findsOneWidget);
    await tapText(tester, 'Canva');
    await tapText(tester, 'Barista'); // tapping a chosen skill removes it
    expect(find.text('Skills (1 of 10)'), findsOneWidget);
    await enterField(tester, 'About me', 'I like making posters.');
    await tapText(tester, 'Save');

    expect(profile.lastUpdate?.skillIds, ['s-canva']);
    expect(profile.lastUpdate?.about, 'I like making posters.');
    expect(profile.lastUpdate?.fullName, 'Aisyah Rahman');
    expect(profile.lastUpdate?.businessName, isNull);
    expect(auth.calls, contains('me'));
    // Back on the profile, with the change showing.
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Canva'), findsOneWidget);
    expect(find.text('Barista'), findsNothing);
    expect(find.text('I like making posters.'), findsOneWidget);
  });

  testWidgets('a verified name is shown but cannot be edited', (tester) async {
    final profile = FakeProfileRepository(
      current: fakeProfile(fullNameLocked: true),
    );
    await _pumpMe(tester, profile);
    await tapText(tester, 'Edit profile');
    expect(
      find.text('Checked against your ID, so it cannot be changed.'),
      findsOneWidget,
    );
    await tapText(tester, 'Save');
    expect(profile.lastUpdate, isNotNull);
    expect(profile.lastUpdate?.fullName, isNull);
  });

  testWidgets('a photo can be added, changed and removed', (tester) async {
    final profile = FakeProfileRepository();
    await _pumpMe(tester, profile);
    await tapText(tester, 'Edit profile');

    await tapText(tester, 'Add a photo');
    await tapText(tester, 'Choose from library');
    expect(profile.photosSet, 1);
    expect(find.text('Change photo'), findsOneWidget);

    await tapText(tester, 'Remove');
    expect(profile.current.photoUrl, isNull);
    expect(find.text('Add a photo'), findsOneWidget);
  });

  testWidgets(
    'a poster edits business details; no skills and no AI chat (screen 29)',
    (tester) async {
      final profile = FakeProfileRepository(current: fakePosterProfile());
      final auth = await _pumpMe(
        tester,
        profile,
        accountType: AccountType.individualPoster,
        fullName: 'Farah Lim',
        verification: FakeVerificationRepository(
          current: fakeSummary([fakeItem(VerificationType.identity)]),
        ),
      );
      expect(find.text('Individual poster'), findsOneWidget);
      expect(find.text('Skills'), findsNothing);
      expect(find.text('Build my profile with AI'), findsNothing);
      expect(find.text('Jobs posted'), findsOneWidget);

      await tapText(tester, 'Edit profile');
      expect(find.textContaining('Skills ('), findsNothing);
      await enterField(tester, 'Business name (optional)', 'Kopi Corner');
      await enterField(tester, 'About', 'Neighbourhood café in SS15.');
      await tapText(tester, 'Save');

      expect(profile.lastUpdate?.businessName, 'Kopi Corner');
      expect(profile.lastUpdate?.skillIds, isNull);
      // The session is re-read, because a business name changes the account type.
      expect(auth.calls, contains('me'));
      expect(find.text('Kopi Corner'), findsOneWidget);
      expect(find.text('Neighbourhood café in SS15.'), findsOneWidget);
    },
  );

  group('AI profile chat (leader decisions D7 to D9)', () {
    const question = ProfileAssistantReplyDto(
      reply: 'Thanks. What work have you done before?',
    );
    final suggestion = ProfileAssistantReplyDto(
      reply: 'Here is a suggestion.',
      proposal: ProfileProposalDto(
        skills: [fakeSkills[0], fakeSkills[2]],
        about: 'Design student who has worked as a barista.',
      ),
    );

    testWidgets('asks, suggests, and saves only when the student accepts', (
      tester,
    ) async {
      final profile = FakeProfileRepository()
        ..assistantReplies.addAll([question, suggestion]);
      await _pumpMe(tester, profile);
      await tapText(tester, 'Build my profile with AI');

      expect(find.text('Profile helper'), findsOneWidget);
      expect(find.text(ProfileAssistantPage.greeting), findsOneWidget);
      // The student is told where the messages go before typing anything.
      expect(find.textContaining('Claude, by Anthropic'), findsOneWidget);

      await _say(tester, 'I study design.');
      expect(
        find.text('Thanks. What work have you done before?'),
        findsOneWidget,
      );
      expect(find.text('Suggested profile'), findsNothing);

      await _say(tester, 'I was a barista and I use Canva.');
      // The whole conversation is sent each turn; the greeting is not part of it.
      expect(profile.assistantRequests.last.map((m) => m.content), [
        'I study design.',
        'Thanks. What work have you done before?',
        'I was a barista and I use Canva.',
      ]);
      expect(profile.assistantRequests.last.first.role, AssistantRole.user);
      expect(find.text('Suggested profile'), findsOneWidget);
      expect(
        find.text('Design student who has worked as a barista.'),
        findsOneWidget,
      );
      expect(profile.lastUpdate, isNull);

      await tapText(tester, 'Use this profile');
      expect(profile.lastUpdate?.skillIds, ['s-barista', 's-canva']);
      expect(
        profile.lastUpdate?.about,
        'Design student who has worked as a barista.',
      );
      // Back on the profile with the new skills.
      expect(find.text('Edit profile'), findsOneWidget);
      expect(find.text('Barista'), findsOneWidget);
      expect(find.text('Canva'), findsOneWidget);
    });

    testWidgets('a failed answer can be asked for again', (tester) async {
      final profile = FakeProfileRepository()
        ..assistantReplies.addAll([
          const ApiFailure(
            code: 'ASSISTANT_UNAVAILABLE',
            message: 'The assistant could not answer. Try again in a moment, or fill in your profile yourself.',
          ),
          question,
        ]);
      await _pumpMe(tester, profile);
      await tapText(tester, 'Build my profile with AI');

      await _say(tester, 'I study design.');
      expect(
        find.textContaining('The assistant could not answer.'),
        findsOneWidget,
      );
      expect(find.text('I study design.'), findsOneWidget);

      await tapText(tester, 'Try again');
      expect(profile.assistantRequests, hasLength(2));
      expect(profile.assistantRequests.last.single.content, 'I study design.');
      expect(
        find.text('Thanks. What work have you done before?'),
        findsOneWidget,
      );
      expect(
        find.textContaining('The assistant could not answer.'),
        findsNothing,
      );
    });
  });
}
