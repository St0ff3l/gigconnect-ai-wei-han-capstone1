import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/auth/auth_failure.dart';

class AuthFormState extends Equatable {
  const AuthFormState({this.busy = false, this.failure});
  final bool busy;
  final AuthFailure? failure;

  @override
  List<Object?> get props => [busy, failure?.code, failure?.attemptsLeft];
}

/// Runs one auth request at a time and keeps its failure for the screen to show.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit() : super(const AuthFormState());

  /// Returns the result, or null when the request failed (the failure is in the state).
  Future<T?> run<T>(Future<T> Function() request) async {
    if (state.busy) return null;
    emit(const AuthFormState(busy: true));
    try {
      final result = await request();
      emit(const AuthFormState());
      return result;
    } on AuthFailure catch (failure) {
      emit(AuthFormState(failure: failure));
      return null;
    }
  }

  void clearFailure() => emit(const AuthFormState());
}
