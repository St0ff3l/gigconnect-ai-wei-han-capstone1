import 'package:dio/dio.dart';

/// An API error the screens can show. [code] is the API's stable error code.
class ApiFailure implements Exception {
  const ApiFailure({
    required this.code,
    required this.message,
    this.attemptsLeft,
    this.retryAfterSeconds,
  });

  factory ApiFailure.from(Object error) {
    if (error is ApiFailure) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['code'] is String) {
        final message = data['message'];
        return ApiFailure(
          code: data['code'] as String,
          message: message is String ? message : _fallback,
          attemptsLeft: (data['attemptsLeft'] as num?)?.toInt(),
          retryAfterSeconds: (data['retryAfterSeconds'] as num?)?.toInt(),
        );
      }
      if (error.response?.statusCode == 400) {
        return const ApiFailure(
          code: 'INVALID_INPUT',
          message: 'Some details are not valid. Check the form and try again.',
        );
      }
      if (error.response == null) {
        return const ApiFailure(
          code: 'NETWORK',
          message:
              "Can't reach GigConnect. Check your connection and try again.",
        );
      }
    }
    return const ApiFailure(code: 'UNKNOWN', message: _fallback);
  }

  static const _fallback = 'Something went wrong. Try again.';

  final String code;
  final String message;
  final int? attemptsLeft;
  final int? retryAfterSeconds;

  @override
  String toString() => 'ApiFailure($code: $message)';
}
