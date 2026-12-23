import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../../announcements/domain/announcement.dart';
import '../../events/domain/campus_event.dart';
import '../../kitabs/domain/kitab.dart';
import '../../schedule/domain/qirat_session.dart';

class HomeDashboard {
  const HomeDashboard({
    required this.latestAnnouncements,
    required this.upcomingQiratSessions,
    required this.upcomingEvents,
    required this.unreadNotificationCount,
    required this.currentKitab,
    required this.relevantLearningMaterials,
    this.recentEvents = const [],
  });

  final List<Announcement> latestAnnouncements;
  final List<QiratSession> upcomingQiratSessions;
  final List<CampusEvent> upcomingEvents;
  final List<CampusEvent> recentEvents;
  final int unreadNotificationCount;
  final Kitab? currentKitab;
  final List<Kitab> relevantLearningMaterials;
}

final homeDashboardProvider = FutureProvider<HomeDashboard>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  final response = await session.get('/api/dashboard', authorized: true);
  final data =
      (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;

  List<T> parseList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final list = data[key] as List?;
    return (list ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList();
  }

  final currentKitab = data['currentKitab'];

  return HomeDashboard(
    latestAnnouncements: parseList(
      'latestAnnouncements',
      Announcement.fromJson,
    ),
    upcomingQiratSessions: parseList(
      'upcomingQiratSessions',
      QiratSession.fromJson,
    ),
    upcomingEvents: parseList('upcomingEvents', CampusEvent.fromJson),
    recentEvents: parseList('recentEvents', CampusEvent.fromJson),
    unreadNotificationCount:
        (data['unreadNotificationCount'] as num?)?.toInt() ?? 0,
    currentKitab: currentKitab is Map<String, dynamic>
        ? Kitab.fromJson(currentKitab)
        : null,
    relevantLearningMaterials: parseList(
      'relevantLearningMaterials',
      Kitab.fromJson,
    ),
  );
});
