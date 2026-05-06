import '../providers/api_client.dart';
import '../models/session_model.dart';

class SessionRepository {
  final _dio = ApiClient.instance;

  Future<SessionModel> bookSession({
    required int teacherId,
    required String skill,
    required double durationHours,
    required DateTime scheduledAt,
    String notes = '',
  }) async {
    final res = await _dio.post('/sessions', data: {
      'teacherId': teacherId,
      'skill': skill,
      'durationHours': durationHours,
      'scheduledAt': scheduledAt.toIso8601String(),
      'notes': notes,
    });
    return SessionModel.fromJson(res.data);
  }

  Future<List<SessionModel>> getMySessions(
      {String? role, String? status}) async {
    final res = await _dio.get('/sessions', queryParameters: {
      if (role != null) 'role': role,
      if (status != null) 'status': status,
    });

    if (res.data == null) return [];
    final List list = res.data is List ? res.data : [];
    return list.map((s) => SessionModel.fromJson(s)).toList();
  }

  Future<SessionModel> getSession(int id) async {
    final res = await _dio.get('/sessions/$id');
    return SessionModel.fromJson(res.data);
  }

  Future<SessionModel> confirmSession(int id) async {
    final res = await _dio.patch('/sessions/$id/confirm');
    return SessionModel.fromJson(res.data);
  }

  Future<Map<String, dynamic>> completeSession(int id) async {
    final res = await _dio.patch('/sessions/$id/complete');
    return res.data;
  }

  Future<SessionModel> cancelSession(int id) async {
    final res = await _dio.patch('/sessions/$id/cancel');
    return SessionModel.fromJson(res.data);
  }
}
