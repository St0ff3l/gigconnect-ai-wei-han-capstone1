import 'dart:async';

import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/auth/auth_failure.dart';
import 'package:gigconnect/core/auth/auth_repository.dart';

UserDto fakeUser({
  AccountType accountType = AccountType.localStudent,
  bool needsEmailVerification = false,
  String fullName = 'Aisyah Rahman',
  UserRole role = UserRole.user,
}) => UserDto(
  id: 'u1',
  email: 'aisyah@sd.taylors.edu.my',
  fullName: fullName,
  accountType: accountType,
  role: role,
  needsEmailVerification: needsEmailVerification,
);

/// Stands in for the API. Set a field to a failure to make that call fail.
class FakeAuthRepository implements AuthRepository {
  UserDto? restoredUser;

  /// What [me] answers; defaults to the restored user.
  UserDto? currentUser;
  AuthFailure? logInFailure;
  AuthFailure? verifyFailure;
  StudentSignUpDto? lastStudentSignUp;
  String? lastResetCode;
  final calls = <String>[];

  @override
  Future<UserDto?> restore() async => restoredUser;

  /// Add to it to act as if the API ended the session.
  final sessionEndedController = StreamController<void>.broadcast();

  @override
  Stream<void> get sessionEnded => sessionEndedController.stream;

  @override
  Future<List<UniversityDto>> universities() async => [
    const UniversityDto(id: 'taylors', name: "Taylor's University"),
  ];

  @override
  Future<UserDto> signUpStudent(StudentSignUpDto body) async {
    lastStudentSignUp = body;
    return fakeUser(needsEmailVerification: true);
  }

  @override
  Future<UserDto> signUpPoster(PosterSignUpDto body) async =>
      fakeUser(accountType: AccountType.individualPoster);

  @override
  Future<UserDto> logIn({
    required String email,
    required String password,
  }) async {
    if (logInFailure != null) throw logInFailure!;
    return fakeUser();
  }

  @override
  Future<void> logOut() async => calls.add('logOut');

  @override
  Future<UserDto> me() async {
    calls.add('me');
    return currentUser ?? restoredUser ?? fakeUser();
  }

  @override
  Future<UserDto> verifyEmail(String code) async {
    if (verifyFailure != null) throw verifyFailure!;
    return fakeUser();
  }

  @override
  Future<void> resendEmailCode() async => calls.add('resendEmailCode');

  @override
  Future<void> forgotPassword(String email) async =>
      calls.add('forgotPassword');

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async => lastResetCode = code;
}
