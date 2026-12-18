import '../../api/generated/gig_connect_api.dart';
import '../../core/auth/session_cubit.dart';

/// Who may open the admin screens. This only decides what the app shows: every admin
/// endpoint checks the role again on the server (admin scope, rule 6).
extension AdminAccess on SignedIn {
  bool get isAdmin => switch (user.role) {
    UserRoleKnown(value: UserRoleValue.admin) ||
    UserRoleKnown(value: UserRoleValue.superAdmin) => true,
    _ => false,
  };

  /// The line under the Admin's name in the sidebar.
  String get roleLabel =>
      user.role == UserRole.superAdmin ? 'Super admin' : 'Admin';
}
