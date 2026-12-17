abstract final class AppRoutes {
  static const onboarding = '/';
  static const home = '/home';
  static const qirat = '/qirat';
  static const reader = '/reader';
  static const downloadComplete = '/download-complete';
  static const audio = '/audio';
  static const downloads = '/downloads';
  static const schedule = '/schedule';
  static const events = '/events';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const upcomingEvents = '/events/upcoming';
  static const eventDetailsPath = '/events/:eventId';

  static String eventDetails(String eventId) => '/events/$eventId';

  static String readerFor(String kitabId) =>
      '$reader?kitabId=${Uri.encodeQueryComponent(kitabId)}';

  static String audioFor({required String kitabId, String? fileId}) {
    final params = {'kitabId': kitabId, 'fileId': ?fileId};
    final query = params.entries
        .map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}')
        .join('&');
    return '$audio?$query';
  }

  static String downloadCompleteFor({required String kitabId, String? fileId}) {
    final params = {'kitabId': kitabId, 'fileId': ?fileId};
    final query = params.entries
        .map((entry) => '${entry.key}=${Uri.encodeQueryComponent(entry.value)}')
        .join('&');
    return '$downloadComplete?$query';
  }
}
