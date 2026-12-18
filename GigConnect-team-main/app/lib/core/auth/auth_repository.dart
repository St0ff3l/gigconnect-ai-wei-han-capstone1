import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../api/generated/gig_connect_api.dart';
import '../config/app_config.dart';
import 'auth_failure.dart';
import 'token_store.dart';

/// Sign-up, login and the session (FR-01, FR-02). Every method throws [AuthFailure].
abstract interface class AuthRepository {
  /// Signs back in with the stored refresh token (or the web cookie); null if none is valid.
  Future<UserDto?> restore();

  /// Fires when the API ends the session while the user is signed in: a request was refused
  /// and the refresh that followed failed (signed out elsewhere, password reset, suspended).
  Stream<void> get sessionEnded;
  Future<List<UniversityDto>> universities();
  Future<UserDto> signUpStudent(StudentSignUpDto body);
  Future<UserDto> signUpPoster(PosterSignUpDto body);
  Future<UserDto> logIn({required String email, required String password});
  Future<void> logOut();

  /// The signed-in user as the API has it now (after a profile change).
  Future<UserDto> me();
  Future<UserDto> verifyEmail(String code);
  Future<void> resendEmailCode();
  Future<void> forgotPassword(String email);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({Dio? dio, TokenStore? tokenStore})
    : _tokens = tokenStore ?? TokenStore.platform(),
      _dio = dio ?? _defaultDio() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _accessToken;
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        // The access token lasts 15 minutes (NFR-05): on a 401, refresh once and retry.
        onError: (error, handler) async {
          final request = error.requestOptions;
          final retryable =
              error.response?.statusCode == 401 &&
              _accessToken != null &&
              request.extra['gcRetried'] != true &&
              !request.path.startsWith('/v1/auth/refresh') &&
              !request.path.startsWith('/v1/auth/log-in');
          if (!retryable) return handler.next(error);
          // Requests that fail together share one refresh (see [restore]).
          if (await restore() == null) {
            _sessionEnded.add(null);
            return handler.next(error);
          }
          request.extra['gcRetried'] = true;
          try {
            handler.resolve(await _dio.fetch<dynamic>(request));
          } on DioException catch (e) {
            handler.next(e);
          }
        },
      ),
    );
    _api = GigConnectApi(_dio);
  }

  static Dio _defaultDio() => Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      // The web app gets its refresh token as an httpOnly cookie (ADR-13).
      headers: {if (kIsWeb) 'X-Client': 'web'},
      extra: {if (kIsWeb) 'withCredentials': true},
    ),
  );

  final Dio _dio;
  final TokenStore _tokens;
  late final GigConnectApi _api;

  /// The signed-in API client, shared with the other repositories.
  GigConnectApi get api => _api;
  String? _accessToken;
  final _sessionEnded = StreamController<void>.broadcast();

  @override
  Stream<void> get sessionEnded => _sessionEnded.stream;

  /// The refresh in progress, shared by every caller until it finishes.
  Future<UserDto?>? _restoring;

  /// One refresh at a time. Two screens' requests that fail together after the 15-minute
  /// token runs out would otherwise send the same refresh token twice; the API treats a
  /// refresh token used twice as stolen and signs the user out on every device.
  @override
  Future<UserDto?> restore() =>
      _restoring ??= _restore().whenComplete(() => _restoring = null);

  Future<UserDto?> _restore() async {
    final stored = await _tokens.readRefreshToken();
    if (!kIsWeb && stored == null) return null;
    try {
      return await _save(
        await _api.identity.refresh(body: RefreshDto(refreshToken: stored)),
      );
    } catch (_) {
      await _clear();
      return null;
    }
  }

  @override
  Future<List<UniversityDto>> universities() =>
      _call(() => _api.identity.list());

  @override
  Future<UserDto> signUpStudent(StudentSignUpDto body) =>
      _call(() async => _save(await _api.identity.signUpStudent(body: body)));

  @override
  Future<UserDto> signUpPoster(PosterSignUpDto body) =>
      _call(() async => _save(await _api.identity.signUpPoster(body: body)));

  @override
  Future<UserDto> logIn({required String email, required String password}) =>
      _call(
        () async => _save(
          await _api.identity.logIn(
            body: LogInDto(email: email, password: password),
          ),
        ),
      );

  @override
  Future<void> logOut() async {
    final stored = await _tokens.readRefreshToken();
    try {
      await _api.identity.logOut(body: RefreshDto(refreshToken: stored));
    } catch (_) {
      // Signing out locally still works when the API cannot be reached.
    }
    await _clear();
  }

  @override
  Future<UserDto> me() => _call(() => _api.identity.me());

  @override
  Future<UserDto> verifyEmail(String code) =>
      _call(() => _api.identity.verifyEmail(body: VerifyCodeDto(code: code)));

  @override
  Future<void> resendEmailCode() =>
      _call(() => _api.identity.resendEmailCode());

  @override
  Future<void> forgotPassword(String email) => _call(
    () => _api.identity.forgotPassword(body: ForgotPasswordDto(email: email)),
  );

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _call(
    () => _api.identity.resetPassword(
      body: ResetPasswordDto(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    ),
  );

  Future<UserDto> _save(AuthSessionDto session) async {
    _accessToken = session.accessToken;
    if (!kIsWeb) await _tokens.writeRefreshToken(session.refreshToken);
    return session.user;
  }

  Future<void> _clear() async {
    _accessToken = null;
    await _tokens.writeRefreshToken(null);
  }

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw AuthFailure.from(e);
    }
  }
}
