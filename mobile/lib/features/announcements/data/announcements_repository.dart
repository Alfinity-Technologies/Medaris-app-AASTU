import '../../../core/network/api_session.dart';
import '../domain/announcement.dart';

class AnnouncementsRepository {
  AnnouncementsRepository(this._session);

  final ApiSession _session;

  Future<List<Announcement>> fetchLatest({int limit = 5}) async {
    final response = await _session.get(
      '/api/announcements/latest',
      query: {'limit': limit},
    );
    final data = (response.data as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Announcement.fromJson)
        .toList();
  }

  Future<List<Announcement>> fetchAll({int page = 1, int limit = 20}) async {
    final response = await _session.get(
      '/api/announcements',
      query: {'page': page, 'limit': limit},
    );
    final data = (response.data as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Announcement.fromJson)
        .toList();
  }

  Future<Announcement> fetchById(String id) async {
    final response = await _session.get('/api/announcements/$id');
    final data = (response.data as Map<String, dynamic>)['data'];
    return Announcement.fromJson(data as Map<String, dynamic>);
  }
}
