import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:medersa_app/app.dart';
import 'package:medersa_app/features/announcements/application/announcement_providers.dart';
import 'package:medersa_app/features/announcements/domain/announcement.dart';
import 'package:medersa_app/features/events/application/event_providers.dart';
import 'package:medersa_app/features/events/domain/campus_event.dart';
import 'package:medersa_app/features/home/application/home_providers.dart';
import 'package:medersa_app/features/kitabs/application/kitab_providers.dart';
import 'package:medersa_app/features/kitabs/domain/kitab.dart';
import 'package:medersa_app/features/profile/application/device_providers.dart';
import 'package:medersa_app/features/profile/domain/device_profile.dart';
import 'package:medersa_app/features/schedule/domain/qirat_session.dart';

const _profile = DeviceProfile(
  installationUuid: 'test-installation',
  languageCode: 'en',
  platform: 'ANDROID',
  notificationsEnabled: true,
  announcements: true,
  kitabs: true,
  events: true,
  profileName: 'Amina Yusuf',
);

final _kitab = Kitab(
  id: 'kitab-1',
  title: 'Tuhfat al-Atfal',
  category: 'Qirat',
  isCurrent: true,
  description: 'An introductory tajvid text.',
  files: const [
    MaterialFile(
      id: 'pdf-1',
      fileName: 'tuhfat.pdf',
      fileRole: 'PDF',
      mimeType: 'application/pdf',
      fileSizeBytes: 2048,
      publicationStatus: 'PUBLISHED',
      isAvailable: true,
    ),
    MaterialFile(
      id: 'audio-1',
      fileName: 'lesson-01.mp3',
      fileRole: 'AUDIO',
      mimeType: 'audio/mpeg',
      fileSizeBytes: 4096,
      publicationStatus: 'PUBLISHED',
      isAvailable: true,
      durationSeconds: 120,
      trackNumber: 1,
    ),
  ],
);

final _announcement = Announcement(
  id: 'announcement-1',
  title: 'Lesson 03',
  body: 'Lesson 03 PDF and audio are now available.',
  category: 'Qirat',
  createdAt: DateTime(2026, 10, 19),
  publishedAt: DateTime(2026, 10, 19),
);

final _event = CampusEvent(
  id: 'event-1',
  title: 'Muhadera: Adab of Learning',
  description: 'A campus talk.',
  eventType: 'MUHADERA',
  category: 'Muhadera',
  startsAt: DateTime(2026, 10, 22, 16),
  endsAt: DateTime(2026, 10, 22, 17),
  location: 'Main Hall',
);

final _session = QiratSession(
  id: 'session-1',
  lessonDate: DateTime.utc(2026, 10, 19),
  startTime: DateTime.utc(1970, 1, 1, 8),
  endTime: DateTime.utc(1970, 1, 1, 9),
  location: 'Room B-204',
  status: 'SCHEDULED',
  kitabId: 'kitab-1',
  lessonTitle: 'Lesson 03 — Noon Sakinah',
);

final _overrides = [
  deviceProfileProvider.overrideWith((ref) async => _profile),
  homeDashboardProvider.overrideWith(
    (ref) async => HomeDashboard(
      latestAnnouncements: [_announcement],
      upcomingQiratSessions: [_session],
      upcomingEvents: [_event],
      unreadNotificationCount: 2,
      currentKitab: _kitab,
      relevantLearningMaterials: const [],
    ),
  ),
  currentKitabProvider.overrideWith((ref) async => _kitab),
  previousKitabsProvider.overrideWith((ref) async => <Kitab>[]),
  latestAnnouncementsProvider.overrideWith((ref) async => [_announcement]),
  eventsProvider.overrideWith((ref) async => [_event]),
];

void main() {
  testWidgets('starts with the four-tab app shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides,
        child: const CampusMedresaApp(),
      ),
    );

    expect(find.text('Campus Medresa App'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Qirat'), findsOneWidget);
    expect(find.text('Events'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);

    for (final tab in ['Qirat', 'Events', 'Profile', 'Home']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsWidgets);
      expect(find.text('Qirat'), findsOneWidget);
      expect(find.text('Events'), findsWidgets);
      expect(find.text('Profile'), findsOneWidget);
    }
  });

  testWidgets('shows profile validation when display name is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides,
        child: const CampusMedresaApp(),
      ),
    );

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    expect(find.text('Profile and Settings'), findsOneWidget);

    final nameField = find.byType(EditableText);
    await tester.enterText(nameField, '');
    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Changes not saved'), findsOneWidget);
    expect(find.textContaining('Enter a display name'), findsWidgets);
    expect(find.textContaining('Cancel edits'), findsOneWidget);
  });

  testWidgets('shows the Qirat materials screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides,
        child: const CampusMedresaApp(),
      ),
    );

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qirat'));
    await tester.pumpAndSettle();

    expect(find.text('Qirat materials'), findsOneWidget);
    expect(find.text('Tuhfat al-Atfal'), findsOneWidget);
    expect(find.text('Open PDF'), findsOneWidget);
    expect(find.text('Listen to Audio'), findsOneWidget);
    expect(find.text('Previous kitabs'), findsOneWidget);
    expect(find.text('Qirat announcements'), findsOneWidget);
    expect(find.textContaining('View weekly schedule'), findsOneWidget);
  });
}
