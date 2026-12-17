import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../data/announcements_repository.dart';
import '../domain/announcement.dart';

final latestAnnouncementsProvider = FutureProvider<List<Announcement>>((
  ref,
) async {
  final session = await ref.watch(apiSessionProvider.future);
  return AnnouncementsRepository(session).fetchLatest();
});

final announcementsProvider = FutureProvider<List<Announcement>>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return AnnouncementsRepository(session).fetchAll();
});

final announcementByIdProvider = FutureProvider.family<Announcement, String>((
  ref,
  id,
) async {
  final session = await ref.watch(apiSessionProvider.future);
  return AnnouncementsRepository(session).fetchById(id);
});
