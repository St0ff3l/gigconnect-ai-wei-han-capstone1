import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the refresh token lives between app launches.
abstract interface class TokenStore {
  Future<String?> readRefreshToken();
  Future<void> writeRefreshToken(String? token);

  /// Mobile: the phone's secure storage. Web: nothing, because the API keeps the
  /// refresh token in an httpOnly cookie the page cannot read (ADR-13).
  factory TokenStore.platform() =>
      kIsWeb ? const _CookieTokenStore() : _SecureTokenStore();
}

class _SecureTokenStore implements TokenStore {
  static const _key = 'gc_refresh_token';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _key);

  @override
  Future<void> writeRefreshToken(String? token) => token == null
      ? _storage.delete(key: _key)
      : _storage.write(key: _key, value: token);
}

class _CookieTokenStore implements TokenStore {
  const _CookieTokenStore();

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> writeRefreshToken(String? token) async {}
}
