import '../providers/api_client.dart';
import '../models/user_model.dart';

class UserRepository {
  final _dio = ApiClient.instance;

  Future<UserModel> getMe() async {
    final res = await _dio.get('/users/me');
    return UserModel.fromJson(res.data);
  }

  Future<UserModel> getUser(int id) async {
    final res = await _dio.get('/users/$id');
    return UserModel.fromJson(res.data);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? bio,
    String? avatar,
    List<String>? learningGoals,
  }) async {
    final res = await _dio.put('/users/me', data: {
      if (name != null) 'name': name,
      if (bio != null) 'bio': bio,
      if (avatar != null) 'avatar': avatar,
      if (learningGoals != null) 'learningGoals': learningGoals,
    });
    return UserModel.fromJson(res.data);
  }

  Future<UserModel> addSkill({
    required String name,
    required String category,
    required String level,
    String description = '',
  }) async {
    final res = await _dio.post('/users/me/skills', data: {
      'name': name,
      'category': category,
      'level': level,
      'description': description,
    });
    return UserModel.fromJson(res.data);
  }

  Future<UserModel> deleteSkill(int skillId) async {
    final res = await _dio.delete('/users/me/skills/$skillId');
    return UserModel.fromJson(res.data);
  }

  Future<List<UserModel>> matchSkill(String query, {String? category}) async {
    final res = await _dio.get('/users/match/skills', queryParameters: {
      'q': query,
      if (category != null) 'category': category,
    });

    if (res.data == null) return [];
    final List list = res.data is List ? res.data : [];
    return list.map((u) => UserModel.fromJson(u)).toList();
  }
}
