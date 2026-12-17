import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_session.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';

final notificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  final session = await ref.watch(apiSessionProvider.future);
  return NotificationsRepository(session).fetchAll();
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final session = await ref.watch(apiSessionProvider.future);
  return NotificationsRepository(session).fetchUnreadCount();
});
