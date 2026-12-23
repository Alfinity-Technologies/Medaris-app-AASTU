// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AASTU Medresa';

  @override
  String get welcome => 'A thoughtful place to learn.';

  @override
  String get introduction =>
      'Keep your Qirat lessons, study materials, and campus updates together.';

  @override
  String get getStarted => 'Get started';

  @override
  String get home => 'Home';

  @override
  String get learningHub => 'Your learning hub';

  @override
  String get homeIntroduction =>
      'Choose a place to continue your studies or stay connected with campus.';

  @override
  String get study => 'Study';

  @override
  String get campus => 'Campus';

  @override
  String get qirat => 'Qirat';

  @override
  String get qiratDescription =>
      'Kitabs, announcements, and learning resources';

  @override
  String get pdfReader => 'PDF reader';

  @override
  String get readerDescription => 'Read and continue your kitab';

  @override
  String get audioLessons => 'Audio lessons';

  @override
  String get audioDescription => 'Listen to lessons and recordings';

  @override
  String get downloads => 'Downloads';

  @override
  String get downloadsDescription => 'Materials saved for offline study';

  @override
  String get schedule => 'Schedule';

  @override
  String get scheduleDescription => 'Weekly classes and room updates';

  @override
  String get events => 'Events';

  @override
  String get eventsDescription => 'Upcoming campus gatherings';

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Profile';

  @override
  String get featureReady =>
      'This section is ready for its first feature implementation.';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try again';

  @override
  String get linkOpenFailed => 'Could not open this link on the device.';

  @override
  String get errorRequestTimeout => 'The request timed out. Please try again.';

  @override
  String get errorConnection =>
      'Unable to connect. Check your internet connection and try again.';

  @override
  String get errorService =>
      'The service returned an error. Please try again later.';

  @override
  String get errorCanceled => 'The request was canceled.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get installationSecretMissing =>
      'Installation secret was not returned by the API.';

  @override
  String get homeAssociation => 'AASTU Muslim Students Association';

  @override
  String get homeLogoLabel => 'AASTU Muslim Students Association logo';

  @override
  String get homeNotificationsTooltip => 'Notifications';

  @override
  String get homeAssalamu => 'Assalamu alaikum,';

  @override
  String homeDearName(String name) {
    return 'Dear $name';
  }

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeUpcomingEvents => 'Upcoming events';

  @override
  String get homeRecentEvents => 'Recent events';

  @override
  String get homeNoEvents => 'No events to show right now.';

  @override
  String get homeAnnouncements => 'Announcements';

  @override
  String get homeNoAnnouncements => 'There are no new announcements.';

  @override
  String get homeKnowledgeTitle => 'Knowledge is the key to success';

  @override
  String get homeKnowledgeSubtitle =>
      'Keep learning, keep growing with Medaris.';

  @override
  String get homeExploreQirat => 'Explore Qirat';

  @override
  String get homeContinueLearning => 'Continue learning';

  @override
  String get homeWeeklySchedule => 'Weekly Qirat schedule';

  @override
  String get homeWeeklyScheduleSubtitle =>
      'Check class times, rooms, and the next session.';

  @override
  String get homeViewSchedule => 'View schedule';

  @override
  String get homeUpcomingCampusEvents => 'Upcoming campus events';

  @override
  String get homeStayConnected => 'Stay connected with gatherings on campus.';

  @override
  String get homeViewEvents => 'View events';

  @override
  String get homeDetailsTba => 'Details to be announced';

  @override
  String get qiratMaterialsTitle => 'Qirat materials';

  @override
  String get qiratNoCurrentKitab => 'No current kitab is published.';

  @override
  String get qiratNoPreviousKitabs => 'No previous kitabs yet.';

  @override
  String get qiratPreviousKitabs => 'Previous kitabs';

  @override
  String get qiratAnnouncementsTitle => 'Qirat announcements';

  @override
  String get qiratNoAnnouncements => 'No announcements yet.';

  @override
  String get qiratSearchHint => 'Search for a kitab...';

  @override
  String get qiratFilterTooltip => 'Filter';

  @override
  String get qiratPublished => 'Published';

  @override
  String get qiratViewAll => 'View All';

  @override
  String get qiratAllCategories => 'All categories';

  @override
  String get qiratNoResults => 'No kitabs match your search.';

  @override
  String qiratCurrentMeta(int count) {
    return 'CURRENT KITAB · $count AUDIO LESSONS';
  }

  @override
  String get qiratPdfSuffix => ' · PDF';

  @override
  String get qiratProgramMaterial => 'Qirat program material';

  @override
  String get qiratOpenPdf => 'Open PDF';

  @override
  String get qiratListenAudio => 'Listen to Audio';

  @override
  String get qiratCompleted => 'Completed';

  @override
  String get qiratViewDetails => 'View details';

  @override
  String get qiratViewWeeklySchedule => 'View weekly schedule';

  @override
  String get qiratNoPdfUploaded => 'No PDF uploaded for this kitab';

  @override
  String qiratMaterialFrom(String category) {
    return '$category material from the Qirat program.';
  }

  @override
  String get qiratAudioTracks => 'Audio tracks';

  @override
  String get qiratNoAudioTracks => 'No audio tracks uploaded for this kitab.';

  @override
  String get qiratPlayOpensPlayer => 'Play opens Audio Player';

  @override
  String get qiratViewPdf => 'View PDF';

  @override
  String get qiratDownloadPdf => 'Download PDF';

  @override
  String qiratLesson(String number) {
    return 'Lesson $number';
  }

  @override
  String get qiratPlay => 'Play';

  @override
  String get qiratDownload => 'Download';

  @override
  String get audioPlayerTitle => 'Audio Player';

  @override
  String get audioKitabDetails => 'Kitab Details';

  @override
  String get audioLoading => 'Loading audio…';

  @override
  String get audioUnavailable => 'Audio unavailable';

  @override
  String get audioStreaming => 'Streaming from the Medaris server';

  @override
  String get audioLesson => 'Audio lesson';

  @override
  String get audioProgram => 'Qirat Program';

  @override
  String audioProgramWithKitab(String title) {
    return '$title • Qirat Program';
  }

  @override
  String get audioDownloadAudio => 'Download Audio';

  @override
  String audioDownloadAudioWithSize(String size) {
    return 'Download Audio • $size';
  }

  @override
  String get audioBack30 => 'Back 30 sec';

  @override
  String get audioForward30 => 'Forward 30 sec';

  @override
  String get audioFinished => '• Finished';

  @override
  String get audioNowPlaying => '• Now playing';

  @override
  String get audioPaused => '• Paused';

  @override
  String audioElapsed(String time) {
    return '$time elapsed';
  }

  @override
  String audioTotal(String time) {
    return '$time total';
  }

  @override
  String get audioNoTrack => 'No audio track is available for this kitab.';

  @override
  String audioDownloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get eventsTitle => 'Mesjid events';

  @override
  String eventsCount(int count) {
    return '$count events · Tap a card to view Event Details.';
  }

  @override
  String get eventsNone => 'No events published yet.';

  @override
  String get eventsUpcomingTitle => 'Events · upcoming';

  @override
  String eventsUpcomingCount(int count) {
    return '$count upcoming events · After today.';
  }

  @override
  String get eventsNoUpcoming => 'No upcoming events yet';

  @override
  String get eventsNoUpcomingBody =>
      'There are no published events after today. Check this week\'s events, or refresh later for campus updates.';

  @override
  String get eventsRefreshUpcoming => 'Refresh upcoming events';

  @override
  String get eventsViewThisWeek => 'View This Week · Events';

  @override
  String get eventsThisWeek => 'This Week';

  @override
  String get eventsThisWeekSelected => 'This Week · Selected';

  @override
  String get eventsUpcoming => 'Upcoming';

  @override
  String get eventsUpcomingSelected => 'Upcoming · Selected';

  @override
  String get eventsDetailsTitle => 'Event Details';

  @override
  String get eventsDateLabel => 'Date';

  @override
  String get eventsTimeLabel => 'Time';

  @override
  String get eventsLocationLabel => 'Location';

  @override
  String get eventsTypeLabel => 'Type';

  @override
  String eventsCampusTime(String time) {
    return '$time · Campus local time';
  }

  @override
  String get eventsPastNote => 'This event has already taken place.';

  @override
  String get eventsUpcomingNote =>
      'This event is upcoming. Check back for updates.';

  @override
  String eventsPosterType(String type) {
    return 'Event poster · $type';
  }

  @override
  String eventsNoPosterType(String type) {
    return 'No event poster · $type';
  }

  @override
  String eventsLocationValue(String location) {
    return 'Location: $location';
  }

  @override
  String eventsTypeValue(String type) {
    return 'Type: $type';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsNone => 'No notifications yet.';

  @override
  String get notificationsMarkRead => 'Mark read';

  @override
  String get notificationsMarkUnread => 'Mark unread';

  @override
  String notificationsUpdateFailed(String error) {
    return 'Could not update: $error';
  }

  @override
  String get profileTitle => 'Profile and Settings';

  @override
  String get profileDisplayName => 'Display Name';

  @override
  String get profileDisplayNameSubtitle => 'Change how your name appears';

  @override
  String get profileEnterName => 'Enter your name';

  @override
  String get profileLanguage => 'Language Preference';

  @override
  String get profileLanguageSubtitle => 'Choose your preferred language';

  @override
  String get profileNotifications => 'Notification Preferences';

  @override
  String get profileNotificationsSubtitle => 'Manage your notifications';

  @override
  String get profileQiratUpdates => 'Qirat updates & new materials';

  @override
  String get profileCampusReminders => 'Campus event reminders';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileSettingsSubtitle => 'Appearance, and more';

  @override
  String get profileNightMode => 'Night mode';

  @override
  String get profileNightModeSubtitle => 'Use a darker appearance';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profileCancelEdits => 'Cancel edits';

  @override
  String get profileChangesNotSaved => 'Changes not saved';

  @override
  String get profileValidationBody =>
      'Please correct the display name. Your previously saved profile is unchanged.';

  @override
  String get profileNameError => 'Enter a display name (2–50 characters).';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String profileSaveFailed(String error) {
    return 'Could not save profile: $error';
  }

  @override
  String profileAppearanceFailed(String error) {
    return 'Could not update appearance: $error';
  }

  @override
  String profileDeviceLabel(String platform) {
    return '$platform device · Qirat Program';
  }

  @override
  String get profileEnglish => 'English';

  @override
  String get profileAmharic => 'Amharic';

  @override
  String get profileArabic => 'Arabic';

  @override
  String get profileStudent => 'Student';

  @override
  String get profileQiratProgram => 'Qirat Program';

  @override
  String get downloadNoKitab => 'No kitab selected.';

  @override
  String get downloadReady => 'Ready — tap below to open the PDF';

  @override
  String get downloadNoPdf => 'No PDF is available for this kitab';

  @override
  String get downloadStreamed =>
      'The file is streamed securely from the Medaris server.';

  @override
  String get downloadPdfNotUploaded => 'PDF not uploaded';

  @override
  String get downloadMaterial => 'Material download';

  @override
  String get downloadDone => 'Done · Kitab Details';

  @override
  String get downloadOpenPdfReader => 'Open PDF · PDF Reader';

  @override
  String downloadFileMeta(String name, String size) {
    return '$name · $size';
  }

  @override
  String downloadOpenFailed(String error) {
    return 'Could not open file: $error';
  }

  @override
  String get scheduleTitle => 'Weekly Qirat schedule';

  @override
  String get schedulePreviousWeek => '< Previous week';

  @override
  String get scheduleNextWeek => 'Next week >';

  @override
  String scheduleNoClasses(String day) {
    return 'No Qirat classes scheduled for $day.';
  }

  @override
  String get scheduleUpdatedBy =>
      'Schedule is updated by the Qirat program team.';

  @override
  String scheduleStatus(String status) {
    return 'Status: $status';
  }
}
