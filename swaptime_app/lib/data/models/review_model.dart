import 'user_model.dart';

class ReviewModel {
  final int id;
  final int sessionId;
  final int reviewerId;
  final int revieweeId;
  final int rating;
  final String comment;
  final String role;
  final UserModel? reviewer;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.sessionId,
    required this.reviewerId,
    required this.revieweeId,
    required this.rating,
    required this.comment,
    required this.role,
    this.reviewer,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return ReviewModel(
      id: parseInt(json['id']),
      sessionId: parseInt(json['sessionId']),
      reviewerId: parseInt(json['reviewerId']),
      revieweeId: parseInt(json['revieweeId']),
      rating: parseInt(json['rating']),
      comment: json['comment']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      reviewer: json['reviewer'] != null && json['reviewer'] is Map
          ? UserModel.fromJson(json['reviewer'])
          : null,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
