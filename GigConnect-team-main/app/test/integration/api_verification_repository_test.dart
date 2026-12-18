// Runs the real verification repository against a running API and the private bucket.
// Skipped unless asked for:
//   cd api && pnpm start:dev            (with docker compose up -d)
//   cd app && GC_API_IT=1 flutter test test/integration
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/api/generated/gig_connect_api.dart';
import 'package:gigconnect/core/api/api_failure.dart';
import 'package:gigconnect/core/auth/auth_repository.dart';
import 'package:gigconnect/core/auth/token_store.dart';
import 'package:gigconnect/core/media/photo_picker.dart';
import 'package:gigconnect/core/verification/verification_repository.dart';

class _MemoryTokenStore implements TokenStore {
  String? token;
  @override
  Future<String?> readRefreshToken() async => token;
  @override
  Future<void> writeRefreshToken(String? value) async => token = value;
}

/// A JPEG header and filler: the API checks the first bytes, not the picture.
PickedPhoto _photo(String name) => PickedPhoto(
  name: name,
  bytes: Uint8List.fromList([
    0xFF,
    0xD8,
    0xFF,
    0xE0,
    0,
    0x10,
    0x4A,
    0x46,
    0x49,
    0x46,
    0,
    1,
    1,
    0,
    0,
    1, //
    ...List.filled(2000, 7),
  ]),
);

void main() {
  final enabled = Platform.environment['GC_API_IT'] == '1';

  test(
    'a poster uploads through pre-signed URLs, is rejected once, then verified',
    () async {
      final auth = ApiAuthRepository(
        dio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        tokenStore: _MemoryTokenStore(),
      );
      final verification = ApiVerificationRepository(auth.api);
      await auth.signUpPoster(
        PosterSignUpDto(
          fullName: 'Integration Test',
          email: 'it.${Random().nextInt(1 << 32)}@example.my',
          phone: '+60128884421',
          password: 'correct-horse-battery',
          acceptedTerms: true,
          businessName: 'Kopi Corner',
        ),
      );

      final start = await verification.summary();
      expect(start.verified, isFalse);
      expect(start.items.map((i) => i.type), [
        VerificationType.identity,
        VerificationType.ssm,
      ]);

      // The app refuses a file that is not a photo before asking for an upload URL.
      await expectLater(
        verification.upload(
          DocumentKind.selfie,
          PickedPhoto(bytes: Uint8List.fromList([1, 2, 3]), name: 'notes.txt'),
        ),
        throwsA(
          isA<ApiFailure>().having(
            (f) => f.code,
            'code',
            'UNSUPPORTED_FILE_TYPE',
          ),
        ),
      );

      // The mock provider rejects a file whose name contains "reject".
      final rejected = await verification.submit(
        idDocumentId: await verification.upload(
          DocumentKind.idCard,
          _photo('reject-card.jpg'),
        ),
        selfieDocumentId: await verification.upload(
          DocumentKind.selfie,
          _photo('selfie.jpg'),
        ),
      );
      final identity = rejected.items.first;
      expect(identity.status, VerificationItemStatus.rejected);
      expect(identity.attemptsLeft, 2);
      expect(identity.checks, isNotEmpty);

      final approved = await verification.submit(
        idDocumentId: await verification.upload(
          DocumentKind.idCard,
          _photo('card.jpg'),
        ),
        selfieDocumentId: await verification.upload(
          DocumentKind.selfie,
          _photo('selfie.jpg'),
        ),
      );
      expect(approved.verified, isTrue);

      final withSsm = await verification.submitSsm(
        ssmNumber: '202301012345',
        certificateDocumentId: await verification.upload(
          DocumentKind.ssmCertificate,
          _photo('ssm.jpg'),
        ),
      );
      expect(withSsm.items.last.status, VerificationItemStatus.approved);
    },
    skip: enabled ? false : 'Set GC_API_IT=1 with the API running',
  );
}
