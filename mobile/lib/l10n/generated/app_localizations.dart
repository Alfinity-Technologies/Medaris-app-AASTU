import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AASTU Medresa'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'A thoughtful place to learn.'**
  String get welcome;

  /// No description provided for @introduction.
  ///
  /// In en, this message translates to:
  /// **'Keep your Qirat lessons, study materials, and campus updates together.'**
  String get introduction;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @learningHub.
  ///
  /// In en, this message translates to:
  /// **'Your learning hub'**
  String get learningHub;

  /// No description provided for @homeIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Choose a place to continue your studies or stay connected with campus.'**
  String get homeIntroduction;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @campus.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get campus;

  /// No description provided for @qirat.
  ///
  /// In en, this message translates to:
  /// **'Qirat'**
  String get qirat;

  /// No description provided for @qiratDescription.
  ///
  /// In en, this message translates to:
  /// **'Kitabs, announcements, and learning resources'**
  String get qiratDescription;

  /// No description provided for @pdfReader.
  ///
  /// In en, this message translates to:
  /// **'PDF reader'**
  String get pdfReader;

  /// No description provided for @readerDescription.
  ///
  /// In en, this message translates to:
  /// **'Read and continue your kitab'**
  String get readerDescription;

  /// No description provided for @audioLessons.
  ///
  /// In en, this message translates to:
  /// **'Audio lessons'**
  String get audioLessons;

  /// No description provided for @audioDescription.
  ///
  /// In en, this message translates to:
  /// **'Listen to lessons and recordings'**
  String get audioDescription;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @downloadsDescription.
  ///
  /// In en, this message translates to:
  /// **'Materials saved for offline study'**
  String get downloadsDescription;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @scheduleDescription.
  ///
  /// In en, this message translates to:
  /// **'Weekly classes and room updates'**
  String get scheduleDescription;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @eventsDescription.
  ///
  /// In en, this message translates to:
  /// **'Upcoming campus gatherings'**
  String get eventsDescription;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @featureReady.
  ///
  /// In en, this message translates to:
  /// **'This section is ready for its first feature implementation.'**
  String get featureReady;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link on the device.'**
  String get linkOpenFailed;

  /// No description provided for @errorRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get errorRequestTimeout;

  /// No description provided for @errorConnection.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your internet connection and try again.'**
  String get errorConnection;

  /// No description provided for @errorService.
  ///
  /// In en, this message translates to:
  /// **'The service returned an error. Please try again later.'**
  String get errorService;

  /// No description provided for @errorCanceled.
  ///
  /// In en, this message translates to:
  /// **'The request was canceled.'**
  String get errorCanceled;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @installationSecretMissing.
  ///
  /// In en, this message translates to:
  /// **'Installation secret was not returned by the API.'**
  String get installationSecretMissing;

  /// No description provided for @homeAssociation.
  ///
  /// In en, this message translates to:
  /// **'AASTU Muslim Students Association'**
  String get homeAssociation;

  /// No description provided for @homeLogoLabel.
  ///
  /// In en, this message translates to:
  /// **'AASTU Muslim Students Association logo'**
  String get homeLogoLabel;

  /// No description provided for @homeNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotificationsTooltip;

  /// No description provided for @homeAssalamu.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum,'**
  String get homeAssalamu;

  /// No description provided for @homeDearName.
  ///
  /// In en, this message translates to:
  /// **'Dear {name}'**
  String homeDearName(String name);

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get homeUpcomingEvents;

  /// No description provided for @homeRecentEvents.
  ///
  /// In en, this message translates to:
  /// **'Recent events'**
  String get homeRecentEvents;

  /// No description provided for @homeNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events to show right now.'**
  String get homeNoEvents;

  /// No description provided for @homeAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get homeAnnouncements;

  /// No description provided for @homeNoAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'There are no new announcements.'**
  String get homeNoAnnouncements;

  /// No description provided for @homeKnowledgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Knowledge is the key to success'**
  String get homeKnowledgeTitle;

  /// No description provided for @homeKnowledgeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep learning, keep growing with Medaris.'**
  String get homeKnowledgeSubtitle;

  /// No description provided for @homeExploreQirat.
  ///
  /// In en, this message translates to:
  /// **'Explore Qirat'**
  String get homeExploreQirat;

  /// No description provided for @homeContinueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get homeContinueLearning;

  /// No description provided for @homeWeeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'Weekly Qirat schedule'**
  String get homeWeeklySchedule;

  /// No description provided for @homeWeeklyScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check class times, rooms, and the next session.'**
  String get homeWeeklyScheduleSubtitle;

  /// No description provided for @homeViewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get homeViewSchedule;

  /// No description provided for @homeUpcomingCampusEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming campus events'**
  String get homeUpcomingCampusEvents;

  /// No description provided for @homeStayConnected.
  ///
  /// In en, this message translates to:
  /// **'Stay connected with gatherings on campus.'**
  String get homeStayConnected;

  /// No description provided for @homeViewEvents.
  ///
  /// In en, this message translates to:
  /// **'View events'**
  String get homeViewEvents;

  /// No description provided for @homeDetailsTba.
  ///
  /// In en, this message translates to:
  /// **'Details to be announced'**
  String get homeDetailsTba;

  /// No description provided for @qiratMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Qirat materials'**
  String get qiratMaterialsTitle;

  /// No description provided for @qiratNoCurrentKitab.
  ///
  /// In en, this message translates to:
  /// **'No current kitab is published.'**
  String get qiratNoCurrentKitab;

  /// No description provided for @qiratNoPreviousKitabs.
  ///
  /// In en, this message translates to:
  /// **'No previous kitabs yet.'**
  String get qiratNoPreviousKitabs;

  /// No description provided for @qiratPreviousKitabs.
  ///
  /// In en, this message translates to:
  /// **'Previous kitabs'**
  String get qiratPreviousKitabs;

  /// No description provided for @qiratAnnouncementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Qirat announcements'**
  String get qiratAnnouncementsTitle;

  /// No description provided for @qiratNoAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet.'**
  String get qiratNoAnnouncements;

  /// No description provided for @qiratSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a kitab...'**
  String get qiratSearchHint;

  /// No description provided for @qiratFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get qiratFilterTooltip;

  /// No description provided for @qiratPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get qiratPublished;

  /// No description provided for @qiratViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get qiratViewAll;

  /// No description provided for @qiratAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get qiratAllCategories;

  /// No description provided for @qiratNoResults.
  ///
  /// In en, this message translates to:
  /// **'No kitabs match your search.'**
  String get qiratNoResults;

  /// No description provided for @qiratCurrentMeta.
  ///
  /// In en, this message translates to:
  /// **'CURRENT KITAB · {count} AUDIO LESSONS'**
  String qiratCurrentMeta(int count);

  /// No description provided for @qiratPdfSuffix.
  ///
  /// In en, this message translates to:
  /// **' · PDF'**
  String get qiratPdfSuffix;

  /// No description provided for @qiratProgramMaterial.
  ///
  /// In en, this message translates to:
  /// **'Qirat program material'**
  String get qiratProgramMaterial;

  /// No description provided for @qiratOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get qiratOpenPdf;

  /// No description provided for @qiratListenAudio.
  ///
  /// In en, this message translates to:
  /// **'Listen to Audio'**
  String get qiratListenAudio;

  /// No description provided for @qiratCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get qiratCompleted;

  /// No description provided for @qiratViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get qiratViewDetails;

  /// No description provided for @qiratViewWeeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'View weekly schedule'**
  String get qiratViewWeeklySchedule;

  /// No description provided for @qiratNoPdfUploaded.
  ///
  /// In en, this message translates to:
  /// **'No PDF uploaded for this kitab'**
  String get qiratNoPdfUploaded;

  /// No description provided for @qiratMaterialFrom.
  ///
  /// In en, this message translates to:
  /// **'{category} material from the Qirat program.'**
  String qiratMaterialFrom(String category);

  /// No description provided for @qiratAudioTracks.
  ///
  /// In en, this message translates to:
  /// **'Audio tracks'**
  String get qiratAudioTracks;

  /// No description provided for @qiratNoAudioTracks.
  ///
  /// In en, this message translates to:
  /// **'No audio tracks uploaded for this kitab.'**
  String get qiratNoAudioTracks;

  /// No description provided for @qiratPlayOpensPlayer.
  ///
  /// In en, this message translates to:
  /// **'Play opens Audio Player'**
  String get qiratPlayOpensPlayer;

  /// No description provided for @qiratViewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get qiratViewPdf;

  /// No description provided for @qiratDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get qiratDownloadPdf;

  /// No description provided for @qiratLesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String qiratLesson(String number);

  /// No description provided for @qiratPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get qiratPlay;

  /// No description provided for @qiratDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get qiratDownload;

  /// No description provided for @audioPlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio Player'**
  String get audioPlayerTitle;

  /// No description provided for @audioKitabDetails.
  ///
  /// In en, this message translates to:
  /// **'Kitab Details'**
  String get audioKitabDetails;

  /// No description provided for @audioLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading audio…'**
  String get audioLoading;

  /// No description provided for @audioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable'**
  String get audioUnavailable;

  /// No description provided for @audioStreaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming from the Medaris server'**
  String get audioStreaming;

  /// No description provided for @audioLesson.
  ///
  /// In en, this message translates to:
  /// **'Audio lesson'**
  String get audioLesson;

  /// No description provided for @audioProgram.
  ///
  /// In en, this message translates to:
  /// **'Qirat Program'**
  String get audioProgram;

  /// No description provided for @audioProgramWithKitab.
  ///
  /// In en, this message translates to:
  /// **'{title} • Qirat Program'**
  String audioProgramWithKitab(String title);

  /// No description provided for @audioDownloadAudio.
  ///
  /// In en, this message translates to:
  /// **'Download Audio'**
  String get audioDownloadAudio;

  /// No description provided for @audioDownloadAudioWithSize.
  ///
  /// In en, this message translates to:
  /// **'Download Audio • {size}'**
  String audioDownloadAudioWithSize(String size);

  /// No description provided for @audioBack30.
  ///
  /// In en, this message translates to:
  /// **'Back 30 sec'**
  String get audioBack30;

  /// No description provided for @audioForward30.
  ///
  /// In en, this message translates to:
  /// **'Forward 30 sec'**
  String get audioForward30;

  /// No description provided for @audioFinished.
  ///
  /// In en, this message translates to:
  /// **'• Finished'**
  String get audioFinished;

  /// No description provided for @audioNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'• Now playing'**
  String get audioNowPlaying;

  /// No description provided for @audioPaused.
  ///
  /// In en, this message translates to:
  /// **'• Paused'**
  String get audioPaused;

  /// No description provided for @audioElapsed.
  ///
  /// In en, this message translates to:
  /// **'{time} elapsed'**
  String audioElapsed(String time);

  /// No description provided for @audioTotal.
  ///
  /// In en, this message translates to:
  /// **'{time} total'**
  String audioTotal(String time);

  /// No description provided for @audioNoTrack.
  ///
  /// In en, this message translates to:
  /// **'No audio track is available for this kitab.'**
  String get audioNoTrack;

  /// No description provided for @audioDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String audioDownloadFailed(String error);

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mesjid events'**
  String get eventsTitle;

  /// No description provided for @eventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} events · Tap a card to view Event Details.'**
  String eventsCount(int count);

  /// No description provided for @eventsNone.
  ///
  /// In en, this message translates to:
  /// **'No events published yet.'**
  String get eventsNone;

  /// No description provided for @eventsUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Events · upcoming'**
  String get eventsUpcomingTitle;

  /// No description provided for @eventsUpcomingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} upcoming events · After today.'**
  String eventsUpcomingCount(int count);

  /// No description provided for @eventsNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events yet'**
  String get eventsNoUpcoming;

  /// No description provided for @eventsNoUpcomingBody.
  ///
  /// In en, this message translates to:
  /// **'There are no published events after today. Check this week\'s events, or refresh later for campus updates.'**
  String get eventsNoUpcomingBody;

  /// No description provided for @eventsRefreshUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Refresh upcoming events'**
  String get eventsRefreshUpcoming;

  /// No description provided for @eventsViewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'View This Week · Events'**
  String get eventsViewThisWeek;

  /// No description provided for @eventsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get eventsThisWeek;

  /// No description provided for @eventsThisWeekSelected.
  ///
  /// In en, this message translates to:
  /// **'This Week · Selected'**
  String get eventsThisWeekSelected;

  /// No description provided for @eventsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get eventsUpcoming;

  /// No description provided for @eventsUpcomingSelected.
  ///
  /// In en, this message translates to:
  /// **'Upcoming · Selected'**
  String get eventsUpcomingSelected;

  /// No description provided for @eventsDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Event Details'**
  String get eventsDetailsTitle;

  /// No description provided for @eventsDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventsDateLabel;

  /// No description provided for @eventsTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get eventsTimeLabel;

  /// No description provided for @eventsLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get eventsLocationLabel;

  /// No description provided for @eventsTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get eventsTypeLabel;

  /// No description provided for @eventsCampusTime.
  ///
  /// In en, this message translates to:
  /// **'{time} · Campus local time'**
  String eventsCampusTime(String time);

  /// No description provided for @eventsPastNote.
  ///
  /// In en, this message translates to:
  /// **'This event has already taken place.'**
  String get eventsPastNote;

  /// No description provided for @eventsUpcomingNote.
  ///
  /// In en, this message translates to:
  /// **'This event is upcoming. Check back for updates.'**
  String get eventsUpcomingNote;

  /// No description provided for @eventsPosterType.
  ///
  /// In en, this message translates to:
  /// **'Event poster · {type}'**
  String eventsPosterType(String type);

  /// No description provided for @eventsNoPosterType.
  ///
  /// In en, this message translates to:
  /// **'No event poster · {type}'**
  String eventsNoPosterType(String type);

  /// No description provided for @eventsLocationValue.
  ///
  /// In en, this message translates to:
  /// **'Location: {location}'**
  String eventsLocationValue(String location);

  /// No description provided for @eventsTypeValue.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String eventsTypeValue(String type);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsNone.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationsNone;

  /// No description provided for @notificationsMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get notificationsMarkRead;

  /// No description provided for @notificationsMarkUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark unread'**
  String get notificationsMarkUnread;

  /// No description provided for @notificationsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {error}'**
  String notificationsUpdateFailed(String error);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile and Settings'**
  String get profileTitle;

  /// No description provided for @profileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get profileDisplayName;

  /// No description provided for @profileDisplayNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change how your name appears'**
  String get profileDisplayNameSubtitle;

  /// No description provided for @profileEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get profileEnterName;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language Preference'**
  String get profileLanguage;

  /// No description provided for @profileLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get profileLanguageSubtitle;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get profileNotifications;

  /// No description provided for @profileNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your notifications'**
  String get profileNotificationsSubtitle;

  /// No description provided for @profileQiratUpdates.
  ///
  /// In en, this message translates to:
  /// **'Qirat updates & new materials'**
  String get profileQiratUpdates;

  /// No description provided for @profileCampusReminders.
  ///
  /// In en, this message translates to:
  /// **'Campus event reminders'**
  String get profileCampusReminders;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance, and more'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileNightMode.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get profileNightMode;

  /// No description provided for @profileNightModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use a darker appearance'**
  String get profileNightModeSubtitle;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSaveChanges;

  /// No description provided for @profileCancelEdits.
  ///
  /// In en, this message translates to:
  /// **'Cancel edits'**
  String get profileCancelEdits;

  /// No description provided for @profileChangesNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes not saved'**
  String get profileChangesNotSaved;

  /// No description provided for @profileValidationBody.
  ///
  /// In en, this message translates to:
  /// **'Please correct the display name. Your previously saved profile is unchanged.'**
  String get profileValidationBody;

  /// No description provided for @profileNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name (2–50 characters).'**
  String get profileNameError;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save profile: {error}'**
  String profileSaveFailed(String error);

  /// No description provided for @profileAppearanceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update appearance: {error}'**
  String profileAppearanceFailed(String error);

  /// No description provided for @profileDeviceLabel.
  ///
  /// In en, this message translates to:
  /// **'{platform} device · Qirat Program'**
  String profileDeviceLabel(String platform);

  /// No description provided for @profileEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileEnglish;

  /// No description provided for @profileAmharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get profileAmharic;

  /// No description provided for @profileArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get profileArabic;

  /// No description provided for @profileStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get profileStudent;

  /// No description provided for @profileQiratProgram.
  ///
  /// In en, this message translates to:
  /// **'Qirat Program'**
  String get profileQiratProgram;

  /// No description provided for @downloadNoKitab.
  ///
  /// In en, this message translates to:
  /// **'No kitab selected.'**
  String get downloadNoKitab;

  /// No description provided for @downloadReady.
  ///
  /// In en, this message translates to:
  /// **'Ready — tap below to open the PDF'**
  String get downloadReady;

  /// No description provided for @downloadNoPdf.
  ///
  /// In en, this message translates to:
  /// **'No PDF is available for this kitab'**
  String get downloadNoPdf;

  /// No description provided for @downloadStreamed.
  ///
  /// In en, this message translates to:
  /// **'The file is streamed securely from the Medaris server.'**
  String get downloadStreamed;

  /// No description provided for @downloadPdfNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'PDF not uploaded'**
  String get downloadPdfNotUploaded;

  /// No description provided for @downloadMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material download'**
  String get downloadMaterial;

  /// No description provided for @downloadDone.
  ///
  /// In en, this message translates to:
  /// **'Done · Kitab Details'**
  String get downloadDone;

  /// No description provided for @downloadOpenPdfReader.
  ///
  /// In en, this message translates to:
  /// **'Open PDF · PDF Reader'**
  String get downloadOpenPdfReader;

  /// No description provided for @downloadFileMeta.
  ///
  /// In en, this message translates to:
  /// **'{name} · {size}'**
  String downloadFileMeta(String name, String size);

  /// No description provided for @downloadOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open file: {error}'**
  String downloadOpenFailed(String error);

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Qirat schedule'**
  String get scheduleTitle;

  /// No description provided for @schedulePreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'< Previous week'**
  String get schedulePreviousWeek;

  /// No description provided for @scheduleNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week >'**
  String get scheduleNextWeek;

  /// No description provided for @scheduleNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No Qirat classes scheduled for {day}.'**
  String scheduleNoClasses(String day);

  /// No description provided for @scheduleUpdatedBy.
  ///
  /// In en, this message translates to:
  /// **'Schedule is updated by the Qirat program team.'**
  String get scheduleUpdatedBy;

  /// No description provided for @scheduleStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String scheduleStatus(String status);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
