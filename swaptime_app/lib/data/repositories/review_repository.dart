import '../providers/api_client.dart';
import '../models/review_model.dart';

class ReviewRepository {
  final _dio = ApiClient.instance;

  Future<ReviewModel> submitReview({
    required int sessionId,
    required int rating,
    String comment = '',
  }) async {
    final res = await _dio.post('/reviews', data: {
      'sessionId': sessionId,
      'rating': rating,
      'comment': comment,
    });
    return ReviewModel.fromJson(res.data);
  }

  Future<List<ReviewModel>> getUserReviews(int userId) async {
    final res = await _dio.get('/reviews/user/$userId');
    if (res.data == null) return [];
    final List list = res.data is List ? res.data : [];
    return list.map((r) => ReviewModel.fromJson(r)).toList();
  }
}
