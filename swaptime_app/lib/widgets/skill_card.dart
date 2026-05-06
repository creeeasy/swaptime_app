import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/teacher_card.dart';
import '../app/routes.dart';
import '../theme/app_theme.dart';
import 'user_avatar.dart';

class SkillCard extends StatelessWidget {
  final TeacherCard data; // ✅ Changed from Map to TeacherCard

  const SkillCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final teacher = data.teacher; // ✅ Direct access
    final skill = data.skill; // ✅ Direct access

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.bookSession, arguments: {
        'teacher': teacher,
        'skill': skill,
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.surface),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Teacher info
            Row(
              children: [
                UserAvatar(url: teacher.avatar, name: teacher.name, radius: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teacher.name,
                          style: const TextStyle(
                              color: AppTheme.textLight,
                              fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          const Icon(Icons.star,
                              color: AppTheme.primary, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            teacher.rating > 0
                                ? '${teacher.rating} (${teacher.reviewCount})'
                                : 'New teacher',
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Time price badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    children: [
                      Text('Time Price',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.dark)),
                      Text('1h / session',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.dark)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppTheme.surface, height: 1),
            const SizedBox(height: 12),

            // Skill info
            Text(skill.name,
                style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            if (skill.description.isNotEmpty)
              Text(skill.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 10),

            // Level + category badges
            Row(
              children: [
                _Badge(skill.category, color: AppTheme.surface),
                const SizedBox(width: 8),
                _Badge(skill.level,
                    color: _levelColor(skill.level).withOpacity(0.2),
                    textColor: _levelColor(skill.level)),
                const Spacer(),
                const Text('Tap to book',
                    style: TextStyle(color: AppTheme.primary, fontSize: 12)),
                const Icon(Icons.arrow_forward_ios,
                    color: AppTheme.primary, size: 12),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _levelColor(String level) {
    switch (level) {
      case 'Expert':
        return AppTheme.primary;
      case 'Intermediate':
        return Colors.blue;
      default:
        return Colors.green;
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _Badge(this.label,
      {required this.color, this.textColor = AppTheme.textMuted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(color: textColor, fontSize: 11)),
    );
  }
}
