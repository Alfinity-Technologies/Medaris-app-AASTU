abstract final class ApiConfig {
  static const _override = String.fromEnvironment('API_BASE_URL');
  static const _deployedApiUrl = 'https://medaris-app-aastu.onrender.com';

  /// Base URL of the Medaris API.
  ///
  /// Override at build time with:
  /// `flutter run --dart-define=API_BASE_URL=https://your-api-host`
  ///
  /// When not provided, use the deployed API. Supply API_BASE_URL for local
  /// development or a different deployment.
  static String get baseUrl {
    if (_override.isNotEmpty &&
        !_override.contains('localhost') &&
        !_override.contains('127.0.0.1') &&
        !_override.contains('10.0.2.2')) {
      return _override.replaceFirst(RegExp(r'/api/?$'), '');
    }
    return _deployedApiUrl;
  }
}
