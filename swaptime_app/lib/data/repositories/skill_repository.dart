// SkillRepository - return TeacherCard list
import 'package:swaptime_app/data/models/teacher_card.dart';
import 'package:swaptime_app/data/providers/api_client.dart';

class SkillRepository {
  final _dio = ApiClient.instance;

  Future<List<TeacherCard>> getAllSkills({String? q, String? category}) async {
    final res = await _dio.get('/skills', queryParameters: {
      if (q != null) 'q': q,
      if (category != null) 'category': category,
    });

    if (res.data == null) return [];
    final List list = res.data is List ? res.data : [];
    return list.map((card) => TeacherCard.fromJson(card)).toList();
  }

  Future<List<String>> getCategories() async {
    final res = await _dio.get('/skills/categories');
    if (res.data == null) return [];
    return List<String>.from(res.data);
  }
}
