import 'user_model.dart';
import 'skill_item.dart';

class TeacherCard {
  final UserModel teacher;
  final SkillItem skill;

  TeacherCard({
    required this.teacher,
    required this.skill,
  });

  factory TeacherCard.fromJson(Map<String, dynamic> json) {
    return TeacherCard(
      teacher: UserModel.fromJson(json['teacher'] ?? {}),
      skill: SkillItem.fromJson(json['skill'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'TeacherCard(teacher: ${teacher.name}, skill: ${skill.name})';
  }
}
