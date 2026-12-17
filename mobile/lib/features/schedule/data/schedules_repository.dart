import '../../../core/network/api_session.dart';
import '../domain/qirat_session.dart';

class SchedulesRepository {
  SchedulesRepository(this._session);

  final ApiSession _session;

  List<QiratSession> _parse(Object? payload) {
    final data = (payload as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(QiratSession.fromJson)
        .toList();
  }

  Future<List<QiratSession>> fetchWeekly(DateTime weekStart) async {
    final date =
        '${weekStart.year.toString().padLeft(4, '0')}-'
        '${weekStart.month.toString().padLeft(2, '0')}-'
        '${weekStart.day.toString().padLeft(2, '0')}';
    final response = await _session.get(
      '/api/qirat-schedules/weekly',
      query: {'start': date},
    );
    return _parse(response.data);
  }

  Future<List<QiratSession>> fetchUpcoming() async {
    final response = await _session.get('/api/qirat-schedules/upcoming');
    return _parse(response.data);
  }

  Future<List<QiratSession>> fetchByDate(DateTime date) async {
    final value =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final response = await _session.get('/api/qirat-schedules/date/$value');
    return _parse(response.data);
  }
}
