/// Route paths. Screens reach each other only through these names.
abstract final class Routes {
  static const loading = '/loading';
  static const welcome = '/';
  static const accountType = '/account-type';
  static const signUpStudent = '/sign-up/student';
  static const signUpPoster = '/sign-up/poster';
  static const logIn = '/log-in';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const verification = '/verification';
  static const verificationStatus = '/verification/status';

  /// The optional SSM number and certificate of a business poster.
  static const verificationSsm = '/verification/ssm';

  /// The University International Office's one-time link (FR-05). Open to anyone with the token.
  static const compliance = '/compliance';
  static const me = '/me';
  static const editProfile = '/me/edit';
  static const profileAssistant = '/me/assistant';
  static const studentHome = '/student';

  /// A job as a student sees it before acceptance (FR-09).
  static String browseJob(String id) => '/student/jobs/$id';
  static const posterHome = '/poster';
  static const postJob = '/poster/jobs/new';
  static String job(String id) => '/poster/jobs/$id';
  static String editJob(String id) => '/poster/jobs/$id/edit';

  /// The admin screens (admin scope A1 to A4). Only an Admin or a super admin opens them.
  static const admin = '/admin';
  static const adminQueue = '/admin/queue';
  static const adminUsers = '/admin/users';
  static const adminJobs = '/admin/jobs';
  static const adminReports = '/admin/reports';
  static const adminAuditLog = '/admin/audit-log';

  /// True for `/admin` and everything under it.
  static bool isAdminLocation(String location) =>
      location == admin || location.startsWith('$admin/');

  /// Open while signed out.
  static const public = {
    welcome,
    accountType,
    signUpStudent,
    signUpPoster,
    logIn,
    forgotPassword,
  };
}
