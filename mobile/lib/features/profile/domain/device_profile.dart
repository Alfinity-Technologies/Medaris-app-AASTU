class DeviceProfile {
  const DeviceProfile({
    required this.installationUuid,
    required this.languageCode,
    required this.platform,
    required this.notificationsEnabled,
    required this.announcements,
    required this.kitabs,
    required this.events,
    this.profileName,
  });

  final String installationUuid;
  final String languageCode;
  final String platform;
  final bool notificationsEnabled;
  final bool announcements;
  final bool kitabs;
  final bool events;
  final String? profileName;

  String get displayName =>
      profileName?.trim().isNotEmpty == true ? profileName!.trim() : 'Student';

  factory DeviceProfile.fromJson(Map<String, dynamic> json) {
    final preferences =
        (json['preferences'] as Map<String, dynamic>?) ?? const {};
    return DeviceProfile(
      installationUuid: json['installationUuid'] as String? ?? '',
      languageCode: json['languageCode'] as String? ?? 'en',
      platform: json['platform'] as String? ?? 'ANDROID',
      notificationsEnabled:
          preferences['notificationsEnabled'] as bool? ?? true,
      announcements: preferences['announcements'] as bool? ?? true,
      kitabs: preferences['kitabs'] as bool? ?? true,
      events: preferences['events'] as bool? ?? true,
      profileName: json['profileName'] as String?,
    );
  }
}
