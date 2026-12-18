/// Client-side checks. The API checks again; these only save a round trip.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _code = RegExp(r'^\d{6}$');

  static String? fullName(String? v) =>
      (v ?? '').trim().length < 2 ? 'Enter your full name.' : null;

  static String? email(String? v) =>
      _email.hasMatch((v ?? '').trim()) ? null : 'Enter a valid email address.';

  static String? phone(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'[\s\-+]'), '');
    return RegExp(r'^\d{8,15}$').hasMatch(digits)
        ? null
        : 'Enter your phone number, e.g. +60 12 345 6789.';
  }

  static String? password(String? v) =>
      (v ?? '').length < 8 ? 'Use at least 8 characters.' : null;

  static String? code(String? v) =>
      _code.hasMatch((v ?? '').trim()) ? null : 'Enter the 6-digit code.';
}
