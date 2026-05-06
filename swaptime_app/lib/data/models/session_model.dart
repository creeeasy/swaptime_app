import 'user_model.dart';

class SessionModel {
  final int id;
  final int teacherId;
  final int learnerId;
  final UserModel? teacher;
  final UserModel? learner;
  final String skill;
  final double durationHours;
  final DateTime scheduledAt;
  final String status;
  final String notes;
  final int creditsTransferred;
  final bool teacherReviewed;
  final bool learnerReviewed;

  SessionModel({
    required this.id,
    required this.teacherId,
    required this.learnerId,
    this.teacher,
    this.learner,
    required this.skill,
    required this.durationHours,
    required this.scheduledAt,
    required this.status,
    required this.notes,
    required this.creditsTransferred,
    required this.teacherReviewed,
    required this.learnerReviewed,
  });

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return SessionModel(
      id: parseInt(json['id']),
      teacherId: parseInt(json['teacherId']),
      learnerId: parseInt(json['learnerId']),
      teacher:
          json['teacher'] is Map ? UserModel.fromJson(json['teacher']) : null,
      learner:
          json['learner'] is Map ? UserModel.fromJson(json['learner']) : null,
      skill: json['skill']?.toString() ?? '',
      durationHours: (json['durationHours'] as num?)?.toDouble() ?? 0.0,
      scheduledAt: DateTime.tryParse(json['scheduledAt']?.toString() ?? '') ??
          DateTime.now(),
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString() ?? '',
      creditsTransferred: parseInt(json['creditsTransferred']),
      teacherReviewed: json['teacherReviewed'] == true,
      learnerReviewed: json['learnerReviewed'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teacherId': teacherId,
      'learnerId': learnerId,
      'skill': skill,
      'durationHours': durationHours,
      'scheduledAt': scheduledAt.toIso8601String(),
      'notes': notes,
    };
  }

  @override
  String toString() {
    return 'SessionModel(id: $id, skill: $skill, status: $status, scheduledAt: $scheduledAt, duration: ${durationHours}h)';
  }
}
