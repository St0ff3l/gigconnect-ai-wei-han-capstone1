import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_access.dart';
import '../../features/admin/admin_placeholder_page.dart';
import '../../features/admin/admin_shell.dart';
import '../../features/admin/queue/review_queue_page.dart';
import '../../features/auth/forgot_password/forgot_password_page.dart';
import '../../features/auth/log_in/log_in_page.dart';
import '../../features/auth/sign_up/poster_sign_up_page.dart';
import '../../features/auth/sign_up/student_sign_up_page.dart';
import '../../features/auth/verify_email/verify_email_page.dart';
import '../../features/browse/browse_job_page.dart';
import '../../features/browse/student_home_page.dart';
import '../../features/jobs/job_page.dart';
import '../../features/jobs/post_job_page.dart';
import '../../features/jobs/poster_home_page.dart';
import '../../features/onboarding/account_type/account_type_page.dart';
import '../../features/onboarding/welcome_page.dart';
import '../../features/profile/edit_profile_page.dart';
import '../../features/profile/me_page.dart';
import '../../features/profile/profile_assistant_page.dart';
import '../../features/verification/compliance_confirm_page.dart';
import '../../features/verification/compliance_status_page.dart';
import '../../features/verification/ssm_page.dart';
import '../../features/verification/verification_page.dart';
import '../auth/session_cubit.dart';
import '../theme/tokens.g.dart';
import 'routes.dart';

GoRouter buildRouter(SessionCubit session) => GoRouter(
  initialLocation: Routes.loading,
  refreshListenable: _StreamListenable(session.stream),
  redirect: (context, state) => _redirect(session.state, state.matchedLocation),
  routes: [
    GoRoute(path: Routes.loading, builder: (_, _) => const _LoadingPage()),
    GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomePage()),
    GoRoute(
      path: Routes.accountType,
      builder: (_, _) => const AccountTypePage(),
    ),
    GoRoute(
      path: Routes.signUpStudent,
      builder: (_, _) => const StudentSignUpPage(),
    ),
    GoRoute(
      path: Routes.signUpPoster,
      builder: (_, _) => const PosterSignUpPage(),
    ),
    GoRoute(
      path: Routes.logIn,
      builder: (_, state) =>
          LogInPage(passwordChanged: state.uri.queryParameters['reset'] == '1'),
    ),
    GoRoute(
      path: Routes.forgotPassword,
      builder: (_, _) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: Routes.verifyEmail,
      builder: (_, _) => const VerifyEmailPage(),
    ),
    GoRoute(
      path: Routes.verification,
      builder: (_, _) => const VerificationPage(),
    ),
    GoRoute(
      path: Routes.verificationStatus,
      builder: (_, _) => const ComplianceStatusPage(),
    ),
    GoRoute(path: Routes.verificationSsm, builder: (_, _) => const SsmPage()),
    GoRoute(
      path: Routes.compliance,
      builder: (_, state) => ComplianceConfirmPage(
        token: state.uri.queryParameters['token'] ?? '',
      ),
    ),
    GoRoute(path: Routes.me, builder: (_, _) => const MePage()),
    GoRoute(
      path: Routes.editProfile,
      builder: (_, _) => const EditProfilePage(),
    ),
    GoRoute(
      path: Routes.profileAssistant,
      builder: (_, _) => const ProfileAssistantPage(),
    ),
    GoRoute(
      path: Routes.studentHome,
      builder: (_, _) => const StudentHomePage(),
    ),
    GoRoute(
      path: '/student/jobs/:id',
      builder: (_, state) => BrowseJobPage(jobId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: Routes.posterHome,
      builder: (_, state) => PosterHomePage(
        // A new key reloads the list after "Post job".
        key: ValueKey(state.uri.toString()),
        justPosted: state.uri.queryParameters['posted'] == '1',
      ),
    ),
    GoRoute(path: Routes.postJob, builder: (_, _) => const PostJobPage()),
    GoRoute(
      path: '/poster/jobs/:id',
      builder: (_, state) => JobPage(jobId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/poster/jobs/:id/edit',
      builder: (_, state) => PostJobPage(jobId: state.pathParameters['id']),
    ),
    // The admin screens. The redirect below lets only an Admin or a super admin in.
    GoRoute(path: Routes.admin, redirect: (_, _) => Routes.adminQueue),
    ShellRoute(
      builder: (_, state, child) =>
          AdminShell(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(
          path: Routes.adminQueue,
          builder: (_, _) => const ReviewQueuePage(),
        ),
        GoRoute(
          path: Routes.adminUsers,
          builder: (_, _) => const AdminPlaceholderPage(title: 'Users'),
        ),
        GoRoute(
          path: Routes.adminJobs,
          builder: (_, _) => const AdminPlaceholderPage(title: 'Jobs'),
        ),
        GoRoute(
          path: Routes.adminReports,
          builder: (_, _) => const AdminPlaceholderPage(title: 'Reports'),
        ),
        GoRoute(
          path: Routes.adminAuditLog,
          builder: (_, _) => const AdminPlaceholderPage(title: 'Audit log'),
        ),
      ],
    ),
  ],
);

/// Where the session allows the user to be. Null keeps the requested location.
@visibleForTesting
String? sessionRedirect(SessionState session, String location) =>
    _redirect(session, location);

String? _redirect(SessionState session, String location) {
  // The international office has no account: its link opens in any session state.
  if (location == Routes.compliance) return null;
  switch (session) {
    case SessionUnknown():
      return location == Routes.loading ? null : Routes.loading;
    case SignedOut():
      return Routes.public.contains(location) ? null : Routes.welcome;
    case SignedIn(:final user) when user.needsEmailVerification:
      return location == Routes.verifyEmail ? null : Routes.verifyEmail;
    case final SignedIn signedIn when signedIn.isAdmin:
      // An Admin or super admin lives in /admin; its home is the queue. Anything else
      // they ask for, including the other account types' screens, leads there.
      if (location == Routes.admin) return Routes.adminQueue;
      return Routes.isAdminLocation(location) ? null : Routes.adminQueue;
    case final SignedIn signedIn:
      // Everyone else is kept out of /admin. The server checks the role as well.
      if (Routes.isAdminLocation(location)) {
        return signedIn.isStudent ? Routes.studentHome : Routes.posterHome;
      }
      // Straight from sign-up, the next step is verification (screens 04 and 19).
      if (_signUpSteps.contains(location)) return Routes.verification;
      final home = signedIn.isStudent ? Routes.studentHome : Routes.posterHome;
      final elsewhere =
          Routes.public.contains(location) ||
          location == Routes.loading ||
          // The other account type's screens.
          location.startsWith(
            signedIn.isStudent ? Routes.posterHome : Routes.studentHome,
          ) ||
          (location == Routes.verificationStatus &&
              !signedIn.isInternational) ||
          (location == Routes.verificationSsm && signedIn.isStudent) ||
          // The AI profile chat is for students (leader decision D9).
          (location == Routes.profileAssistant && !signedIn.isStudent);
      return elsewhere ? home : null;
  }
}

const _signUpSteps = {
  Routes.signUpStudent,
  Routes.signUpPoster,
  Routes.verifyEmail,
};

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: GcColors.surfaceInverse,
    body: Center(child: CircularProgressIndicator(color: GcColors.action)),
  );
}
