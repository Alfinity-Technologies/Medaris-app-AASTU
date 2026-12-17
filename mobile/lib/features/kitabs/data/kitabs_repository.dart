import '../../../core/network/api_session.dart';
import '../domain/kitab.dart';

class KitabsRepository {
  KitabsRepository(this._session);

  final ApiSession _session;

  Future<Kitab?> fetchCurrent() async {
    final response = await _session.get('/api/kitabs/current');
    final data = (response.data as Map<String, dynamic>)['data'];
    return data is Map<String, dynamic> ? Kitab.fromJson(data) : null;
  }

  Future<List<Kitab>> fetchPrevious() async {
    final response = await _session.get('/api/kitabs/previous');
    final data = (response.data as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Kitab.fromJson)
        .toList();
  }

  Future<List<Kitab>> fetchAll() async {
    final response = await _session.get('/api/kitabs');
    final data = (response.data as Map<String, dynamic>)['data'] as List?;
    return (data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Kitab.fromJson)
        .toList();
  }

  Future<Kitab> fetchById(String id) async {
    final response = await _session.get('/api/kitabs/$id');
    final data = (response.data as Map<String, dynamic>)['data'];
    return Kitab.fromJson(data as Map<String, dynamic>);
  }

  /// Returns a short-lived signed URL for a material file.
  Future<String> fetchFileUrl(String fileId) async {
    final response = await _session.get('/api/material-files/$fileId/url');
    final data = (response.data as Map<String, dynamic>)['data'];
    return (data as Map<String, dynamic>)['url'] as String;
  }
}
