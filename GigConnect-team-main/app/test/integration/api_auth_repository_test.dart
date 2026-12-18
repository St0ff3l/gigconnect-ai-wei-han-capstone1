// Runs the real repository and generated client against a running API.
// Skipped unless asked for:
//   cd api && pnpm start:dev            (with docker compose up -d)
//   cd app && GC_API_IT=1 flutter test test/integration
// Mailpit (http://localhost:8025) supplies the emailed code.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/auth/auth_failure.dart';
import 'package:gigconnect/core/auth/auth_repository.dart';
import 'package:gigconnect/core/auth/token_store.dart';

class _MemoryTokenStore implements TokenStore {
  String? token;
  @override
  Future<String?> readRefreshToken() async => token;
  @override
  Future<void> writeRefreshToken(String? value) async => token = value;
}

Future<String> _codeFromMailpit(String to) async {
  final client = HttpClient();
  final request = await client.getUrl(
    Uri.parse('http://localhost:8025/api/v1/search?query=to:$to'),
  );
  final body = await (await request.close()).transform(utf8.decoder).join();
  client.close();
  final snippet =
      ((jsonDecode(body) as Map)['messages'] as List).first['Snippet']
          as String;
  return RegExp(r'\d{6}').firstMatch(snippet)!.group(0)!;
}

void main() {
  final enabled = Platform.environment['GC_API_IT'] == '1';

  test(
    'sign up, confirm email, refresh, log out and log in against the API',
    () async {
      final store = _MemoryTokenStore();
      final repo = ApiAuthRepository(
        dio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        tokenStore: store,
      );
      final email = 'it.${Random().nextInt(1 << 32)}@sd.taylors.edu.my';

      final taylors = (await repo.universities()).firstWhere(
        (u) => u.name == "Taylor's University",
      );
      final user = await repo.signUpStudent(
        StudentSignUpDto(
          fullName: 'Integration Test',
          email: email,
          phone: '012 345 6789',
          password: 'correct-horse-battery',
          acceptedTerms: true,
          universityId: taylors.id,
          isInternational: false,
        ),
      );
      expect(user.needsEmailVerification, isTrue);
      expect(store.token, isNotNull);

      await expectLater(
        repo.verifyEmail('000000'),
        throwsA(
          isA<AuthFailure>().having((f) => f.code, 'code', 'INVALID_CODE'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final confirmed = await repo.verifyEmail(await _codeFromMailpit(email));
      expect(confirmed.needsEmailVerification, isFalse);

      final restored = await repo.restore();
      expect(restored?.email, email);

      await repo.logOut();
      expect(store.token, isNull);

      await expectLater(
        repo.logIn(email: email, password: 'wrong-password'),
        throwsA(
          isA<AuthFailure>().having((f) => f.attemptsLeft, 'attemptsLeft', 4),
        ),
      );
      final again = await repo.logIn(
        email: email,
        password: 'correct-horse-battery',
      );
      expect(again.email, email);
    },
    skip: enabled ? false : 'Set GC_API_IT=1 with the API running',
  );
}
