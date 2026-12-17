import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  static const _override = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the Medaris API.
  ///
  /// Override at build time with:
  /// `flutter run --dart-define=API_BASE_URL=https://your-api-host`
  ///
  /// When not provided we fall back to the local development server. Android
  /// emulators reach the host machine through `10.0.2.2`, everything else uses
  /// `localhost`.
  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:5000';
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:5000'
        : 'http://localhost:5000';
  }
}
