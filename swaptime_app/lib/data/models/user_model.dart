import 'dart:convert';

import 'package:swaptime_app/data/models/skill_item.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String avatar;
  final String bio;
  final int timeBalance;
  final List<SkillItem> skills;
  final List<String> learningGoals;
  final double rating;
  final int reviewCount;
  final double totalHoursTaught;
  final double totalHoursLearned;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatar,
    required this.bio,
    required this.timeBalance,
    required this.skills,
    required this.learningGoals,
    required this.rating,
    required this.reviewCount,
    required this.totalHoursTaught,
    required this.totalHoursLearned,
  });

  String get balanceHours => (timeBalance / 60).toStringAsFixed(1);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return UserModel(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      timeBalance: parseInt(json['timeBalance']),
      skills: (json['skills'] as List? ?? [])
          .map((s) => SkillItem.fromJson(s))
          .toList(),
      learningGoals: _parseList(json['learningGoals']),
      rating: parseDouble(json['rating']),
      reviewCount: parseInt(json['reviewCount']),
      totalHoursTaught: parseDouble(json['totalHoursTaught']),
      totalHoursLearned: parseDouble(json['totalHoursLearned']),
    );
  }

  static List<String> _parseList(dynamic value) {
    if (value == null) return [];
    if (value is List) return List<String>.from(value.map((e) => e.toString()));
    if (value is String) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List)
          return List<String>.from(decoded.map((e) => e.toString()));
      } catch (_) {}
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'avatar': avatar,
      'bio': bio,
      'learningGoals': learningGoals,
    };
  }
}
