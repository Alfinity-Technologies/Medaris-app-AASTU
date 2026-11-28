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
}
