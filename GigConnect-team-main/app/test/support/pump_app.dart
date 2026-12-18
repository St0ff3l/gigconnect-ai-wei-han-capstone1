import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/app.dart';
import 'package:gigconnect/core/app_dependencies.dart';
import 'package:gigconnect/core/theme/app_theme.dart';

import 'fake_auth_repository.dart';
import 'fake_browse_repository.dart';
import 'fake_jobs_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_review_queue_repository.dart';
import 'fake_verification_repository.dart';

/// Pumps the whole app on a 390 × 844 phone (the design frame) with a fake API.
Future<FakeAuthRepository> pumpApp(
  WidgetTester tester, {
  FakeAuthRepository? repository,
  FakeVerificationRepository? verification,
  FakeProfileRepository? profile,
  FakeJobsRepository? jobs,
  FakeBrowseRepository? browse,
  FakeLocationService? location,
  FakePhotoPicker? photoPicker,
  FakeReviewQueueRepository? reviewQueue,

  /// 390 × 844 is the phone frame; the admin screens are drawn at 1440 × 900.
  Size size = const Size(390, 844),
}) async {
  final repo = repository ?? FakeAuthRepository();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GigConnectApp(
      theme: AppTheme.light(useGoogleFonts: false),
      dependencies: AppDependencies(
        auth: repo,
        verification: verification ?? FakeVerificationRepository(),
        profile: profile ?? FakeProfileRepository(),
        jobs: jobs ?? FakeJobsRepository(),
        browse: browse ?? FakeBrowseRepository(),
        location: location ?? FakeLocationService(),
        photoPicker: photoPicker ?? FakePhotoPicker(),
        reviewQueue: reviewQueue ?? FakeReviewQueueRepository(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Types into the field under the label [label].
Future<void> enterField(WidgetTester tester, String label, String text) async {
  final field = find
      .ancestor(of: find.text(label), matching: find.byType(Column))
      .first;
  await tester.enterText(
    find.descendant(of: field, matching: find.byType(EditableText)),
    text,
  );
}
