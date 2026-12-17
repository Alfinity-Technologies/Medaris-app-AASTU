import '../../../core/network/api_session.dart';
import '../domain/app_notification.dart';

class NotificationsRepository {
  NotificationsRepository(this._session);

  final ApiSession _session;

  Future<List<AppNotification>> fetchAll({int page = 1, int limit = 50}) async {
    final response = await _session.get(
      '/api/notifications',
      query: {'page': page, 'limit': limit},
      authorized: true,
    );
    final data = (response.data as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();
  }

  Future<int> fetchUnreadCount() async {
    final response = await _session.get(
      '/api/notifications/unread-count',
      authorized: true,
    );
    final data = (response.data as Map<String, dynamic>)['data'];
    return (data as Map<String, dynamic>)['unreadCount'] as int? ?? 0;
  }

  Future<void> markRead(String id) async {
    await _session.post('/api/notifications/$id/read', authorized: true);
  }

  Future<void> markUnread(String id) async {
    await _session.post('/api/notifications/$id/unread', authorized: true);
  }

  Future<void> markAllRead() async {
    await _session.post('/api/notifications/read-all', authorized: true);
  }
}
