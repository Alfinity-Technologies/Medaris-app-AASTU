import '../../../core/network/api_session.dart';
import '../../../core/storage/installation_store.dart';
import '../domain/device_profile.dart';

class DeviceRepository {
  DeviceRepository(this._session, this._store);

  final ApiSession _session;
  final InstallationStore _store;

  Future<DeviceProfile> fetchProfile() async {
    final response = await _session.get('/api/profiles', authorized: true);
    final data = (response.data as Map<String, dynamic>)['data'];
    return DeviceProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<DeviceProfile> updateProfile({
    String? profileName,
    String? languageCode,
    bool? notificationsEnabled,
    bool? announcements,
    bool? kitabs,
    bool? events,
  }) async {
    final response = await _session.patch(
      '/api/profiles',
      authorized: true,
      body: {
        'profileName': ?profileName,
        'languageCode': ?languageCode,
        if (notificationsEnabled != null ||
            announcements != null ||
            kitabs != null ||
            events != null)
          'preferences': {
            'notificationsEnabled': ?notificationsEnabled,
            'announcements': ?announcements,
            'kitabs': ?kitabs,
            'events': ?events,
          },
      },
    );
    if (languageCode != null) {
      await _store.saveLanguageCode(languageCode);
    }
    final data = (response.data as Map<String, dynamic>)['data'];
    return DeviceProfile.fromJson(data as Map<String, dynamic>);
  }
}
