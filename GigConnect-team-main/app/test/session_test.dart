import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/core/auth/auth_failure.dart';
import 'package:gigconnect/core/auth/auth_repository.dart';
import 'package:gigconnect/core/auth/session_cubit.dart';
import 'package:gigconnect/core/auth/token_store.dart';

import 'support/fake_auth_repository.dart';

void main() {
  group('the session (NFR-05)', () {
    late _FakeApi api;
    late ApiAuthRepository repository;

    setUp(() async {
      api = _FakeApi();
      repository = ApiAuthRepository(
        dio: Dio(BaseOptions(baseUrl: 'http://api.test'))
          ..httpClientAdapter = api,
        tokenStore: _MemoryTokenStore(),
      );
      await repository.logIn(email: 'aisyah@sd.taylors.edu.my', password: 'x');
      // The 15-minute access token has run out.
      api.validToken = 'access-2';
    });

    test(
      'requests that fail together share one refresh and then succeed',
      () async {
        final users = await Future.wait([repository.me(), repository.me()]);

        expect(api.refreshes, 1);
        expect(users.map((u) => u.id), ['u1', 'u1']);
      },
    );

    test('a refresh the API refuses signs the user out', () async {
      api.refreshWorks = false;
      final session = SessionCubit(repository)..signedIn(fakeUser());

      await expectLater(repository.me(), throwsA(isA<AuthFailure>()));
      await Future<void>.delayed(Duration.zero);

      expect(session.state, const SignedOut());
      await session.close();
    });
  });

  test('the session cubit signs out when the repository says so', () async {
    final repository = FakeAuthRepository();
    final session = SessionCubit(repository)..signedIn(fakeUser());

    repository.sessionEndedController.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(session.state, const SignedOut());
    await session.close();
  });
}

/// The API's auth routes: an access token is valid until [validToken] moves on.
class _FakeApi implements HttpClientAdapter {
  String validToken = 'access-1';
  bool refreshWorks = true;
  int refreshes = 0;

  static const _user = {
    'id': 'u1',
    'email': 'aisyah@sd.taylors.edu.my',
    'fullName': 'Aisyah Rahman',
    'accountType': 'LOCAL_STUDENT',
    'role': 'USER',
    'needsEmailVerification': false,
  };

  Map<String, Object> _session(String accessToken) => {
    'accessToken': accessToken,
    'accessTokenExpiresIn': 900,
    'refreshToken': 'refresh-$accessToken',
    'user': _user,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    switch (options.uri.path) {
      case '/v1/auth/log-in':
        return _reply(200, _session('access-1'));
      case '/v1/auth/refresh':
        refreshes++;
        // Slow enough that a second refresh would start before this one ends.
        await Future<void>.delayed(const Duration(milliseconds: 20));
        if (!refreshWorks) {
          return _reply(401, {
            'code': 'SESSION_EXPIRED',
            'message': 'Please log in again.',
          });
        }
        return _reply(200, _session(validToken));
      case '/v1/auth/me':
        final authorised =
            options.headers['Authorization'] == 'Bearer $validToken';
        return authorised
            ? _reply(200, _user)
            : _reply(401, {
                'code': 'SESSION_EXPIRED',
                'message': 'Please log in again.',
              });
    }
    return _reply(404, {'code': 'NOT_FOUND', 'message': 'Not found'});
  }

  ResponseBody _reply(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

class _MemoryTokenStore implements TokenStore {
  String? _token;

  @override
  Future<String?> readRefreshToken() async => _token;

  @override
  Future<void> writeRefreshToken(String? token) async => _token = token;
}
