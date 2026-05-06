import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:swaptime_app/data/models/skill_item.dart';
import '../../data/repositories/user_repository.dart';
import '../auth/auth_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';

class ProfileController extends GetxController {
  final _userRepo = UserRepository();
  final isLoading = false.obs;

  Future<void> addSkill({
    required String name,
    required String category,
    required String level,
    String description = '',
  }) async {
    try {
      isLoading.value = true;
      await _userRepo.addSkill(
          name: name,
          category: category,
          level: level,
          description: description);
      await Get.find<AuthController>().refreshUser();
      Get.snackbar('Done', 'Skill added!', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to add skill',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ FIXED: Changed String to int
  Future<void> deleteSkill(int skillId) async {
    try {
      await _userRepo.deleteSkill(skillId); // ✅ Now passes int
      await Get.find<AuthController>().refreshUser();
      Get.snackbar('Done', 'Skill removed!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove skill',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}

// The rest of ProfileScreen is CORRECT ✅
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final ctrl = Get.put(ProfileController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: auth.logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        foregroundColor: AppTheme.dark,
        onPressed: () => _showAddSkillSheet(context, ctrl),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        final user = auth.currentUser.value;
        if (user == null) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Profile header
            Center(
              child: Column(
                children: [
                  UserAvatar(url: user.avatar, name: user.name, radius: 40),
                  const SizedBox(height: 12),
                  Text(user.name,
                      style: Theme.of(context).textTheme.titleLarge),
                  if (user.bio.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(user.bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textMuted)),
                    ),
                  const SizedBox(height: 12),
                  // Rating
                  if (user.reviewCount > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star,
                            color: AppTheme.primary, size: 18),
                        const SizedBox(width: 4),
                        Text('${user.rating} (${user.reviewCount} reviews)',
                            style: const TextStyle(color: AppTheme.textMuted)),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Stats row
            Row(
              children: [
                _StatCard(
                  label: 'Balance',
                  value: '${user.balanceHours}h',
                  icon: Icons.access_time,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  label: 'Taught',
                  value: '${user.totalHoursTaught.toStringAsFixed(1)}h',
                  icon: Icons.school,
                  color: AppTheme.success,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  label: 'Learned',
                  value: '${user.totalHoursLearned.toStringAsFixed(1)}h',
                  icon: Icons.menu_book,
                  color: Colors.blue,
                ),
              ],
            ),

            const SizedBox(height: 28),
            Row(
              children: [
                const Text('My Skills',
                    style: TextStyle(
                        color: AppTheme.textLight,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _showAddSkillSheet(context, ctrl),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (user.skills.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppTheme.primary.withOpacity(0.3),
                      style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: AppTheme.primary, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first skill to start teaching and earning time credits!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textMuted),
                    ),
                  ],
                ),
              )
            else
              ...user.skills.map((s) => _SkillTile(
                    skill: s,
                    onDelete: () => ctrl.deleteSkill(s.id), // ✅ s.id is int
                  )),
          ],
        );
      }),
    );
  }

  void _showAddSkillSheet(BuildContext context, ProfileController ctrl) {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'General');
    final descCtrl = TextEditingController();
    String level = 'Intermediate';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: StatefulBuilder(builder: (ctx, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add a Skill',
                  style: TextStyle(
                      color: AppTheme.textLight,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: AppTheme.textLight),
                decoration:
                    const InputDecoration(hintText: 'Skill name (e.g. Python)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryCtrl,
                style: const TextStyle(color: AppTheme.textLight),
                decoration: const InputDecoration(
                    hintText: 'Category (e.g. Tech, Language)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                style: const TextStyle(color: AppTheme.textLight),
                decoration: const InputDecoration(
                    hintText: 'Brief description (optional)'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: level,
                dropdownColor: AppTheme.surface,
                style: const TextStyle(color: AppTheme.textLight),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                items: ['Beginner', 'Intermediate', 'Expert']
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setState(() => level = v!),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.isEmpty) return;
                  Get.back();
                  ctrl.addSkill(
                    name: nameCtrl.text.trim(),
                    category: categoryCtrl.text.trim(),
                    level: level,
                    description: descCtrl.text.trim(),
                  );
                },
                child: const Text('Add Skill'),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 15)),
            Text(label,
                style:
                    const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  final SkillItem skill;
  final VoidCallback onDelete;

  const _SkillTile({required this.skill, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                const Icon(Icons.psychology, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(skill.name,
                    style: const TextStyle(
                        color: AppTheme.textLight,
                        fontWeight: FontWeight.w600)),
                Text('${skill.category} · ${skill.level}',
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppTheme.textMuted, size: 20),
            onPressed: () => Get.defaultDialog(
              title: 'Remove skill?',
              middleText: 'Are you sure you want to remove ${skill.name}?',
              backgroundColor: AppTheme.darkCard,
              titleStyle: const TextStyle(color: AppTheme.textLight),
              middleTextStyle: const TextStyle(color: AppTheme.textMuted),
              textConfirm: 'Remove',
              textCancel: 'Cancel',
              confirmTextColor: AppTheme.dark,
              buttonColor: AppTheme.error,
              onConfirm: () {
                Get.back();
                onDelete();
              },
            ),
          ),
        ],
      ),
    );
  }
}
