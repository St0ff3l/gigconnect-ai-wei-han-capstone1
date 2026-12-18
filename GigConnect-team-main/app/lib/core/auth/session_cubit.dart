import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../api/generated/gig_connect_api.dart';
import 'auth_repository.dart';

sealed class SessionState extends Equatable {
  const SessionState();
  @override
  List<Object?> get props => [];
}

/// While the app checks for a saved session at launch.
class SessionUnknown extends SessionState {
  const SessionUnknown();
}

class SignedOut extends SessionState {
  const SignedOut();
}

class SignedIn extends SessionState {
  const SignedIn(this.user);
  final UserDto user;

  bool get isStudent => switch (user.accountType) {
    AccountTypeKnown(value: AccountTypeValue.localStudent) ||
    AccountTypeKnown(value: AccountTypeValue.internationalStudent) => true,
    _ => false,
  };

  bool get isInternational =>
      user.accountType == AccountType.internationalStudent;

  @override
  List<Object?> get props => [
    user.id,
    user.needsEmailVerification,
    user.accountType,
    user.fullName,
  ];
}

/// Who is signed in. The router follows this state.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._repository) : super(const SessionUnknown()) {
    // The API ended the session: the router then shows the welcome screen.
    _ended = _repository.sessionEnded.listen((_) {
      if (state is SignedIn) emit(const SignedOut());
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<void> _ended;

  Future<void> restore() async {
    final user = await _repository.restore();
    emit(user == null ? const SignedOut() : SignedIn(user));
  }

  void signedIn(UserDto user) => emit(SignedIn(user));

  /// Re-reads the user after a profile change (the name, or a poster's account type).
  Future<void> refresh() async {
    if (state is! SignedIn) return;
    try {
      final user = await _repository.me();
      if (state is SignedIn) emit(SignedIn(user));
    } catch (_) {
      // The profile change itself succeeded; the old name shows until the next launch.
    }
  }

  Future<void> logOut() async {
    await _repository.logOut();
    emit(const SignedOut());
  }

  @override
  Future<void> close() async {
    await _ended.cancel();
    return super.close();
  }
}
