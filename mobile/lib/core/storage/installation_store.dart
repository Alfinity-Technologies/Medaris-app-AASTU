import 'package:shared_preferences/shared_preferences.dart';

/// Credentials that identify this app installation to the Medaris API.
class InstallationCredentials {
  const InstallationCredentials({required this.uuid, required this.secret});

  final String uuid;
  final String secret;
}

/// Persists the installation identity and lightweight user settings.
class InstallationStore {
  static const _uuidKey = 'installation_uuid';
  static const _secretKey = 'installation_secret';
  static const _languageKey = 'language_code';

  Future<InstallationCredentials?> readCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final uuid = prefs.getString(_uuidKey);
    final secret = prefs.getString(_secretKey);
    if (uuid == null || uuid.isEmpty || secret == null || secret.isEmpty) {
      return null;
    }
    return InstallationCredentials(uuid: uuid, secret: secret);
  }

  Future<void> saveCredentials(InstallationCredentials credentials) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_uuidKey, credentials.uuid);
    await prefs.setString(_secretKey, credentials.secret);
  }

  Future<String?> readLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey);
  }

  Future<void> saveLanguageCode(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }
}
