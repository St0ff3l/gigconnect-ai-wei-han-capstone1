/// Build-time settings. Pass with --dart-define, e.g.
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000   (Android emulator)
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );
}
