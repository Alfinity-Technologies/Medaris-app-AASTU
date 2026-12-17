import '../../../core/network/api_session.dart';
import '../domain/campus_event.dart';

class EventsRepository {
  EventsRepository(this._session);

  final ApiSession _session;

  List<CampusEvent> _parse(Object? payload) {
    final data = (payload as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CampusEvent.fromJson)
        .toList();
  }

  Future<List<CampusEvent>> fetchAll({int page = 1, int limit = 50}) async {
    final response = await _session.get(
      '/api/events',
      query: {'page': page, 'limit': limit},
    );
    return _parse(response.data);
  }

  Future<List<CampusEvent>> fetchUpcoming() async {
    final response = await _session.get('/api/events/upcoming');
    return _parse(response.data);
  }

  Future<List<CampusEvent>> fetchPast() async {
    final response = await _session.get('/api/events/past');
    return _parse(response.data);
  }

  Future<CampusEvent> fetchById(String id) async {
    final response = await _session.get('/api/events/$id');
    final data = (response.data as Map<String, dynamic>)['data'];
    return CampusEvent.fromJson(data as Map<String, dynamic>);
  }
}
