import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../data/repositories/user_repository.dart';
import '../auth/auth_controller.dart';
import '../../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _repo = UserRepository();
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  bool _loading = false;
  List<String> _goals = [];

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().currentUser.value;
    if (user != null) {
      _nameCtrl.text = user.name;
      _bioCtrl.text = user.bio;
      _goals = List<String>.from(user.learningGoals);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  void _addGoal() {
    final g = _goalCtrl.text.trim();
    if (g.isEmpty || _goals.contains(g)) return;
    setState(() {
      _goals.add(g);
      _goalCtrl.clear();
    });
  }

  void _removeGoal(String g) => setState(() => _goals.remove(g));

  // ✅ UPDATED _save method with Dio error handling
  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      Get.snackbar('Missing field', 'Name cannot be empty',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      setState(() => _loading = true);
      await _repo.updateProfile(
        name: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        learningGoals: _goals,
      );
      // ✅ This now works because we added refreshUser() to AuthController
      await Get.find<AuthController>().refreshUser();
      Get.back();
      Get.snackbar('Success', 'Profile updated',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.success,
          colorText: Colors.white);
    } on DioException catch (e) {
      // ✅ Specific error handling for Dio errors
      final message = e.response?.data['message'] ?? 'Could not save profile';
      Get.snackbar('Error', message,
          snackPosition: SnackPosition.BOTTOM, backgroundColor: AppTheme.error);
    } catch (e) {
      Get.snackbar('Error', 'Could not save profile',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: AppTheme.error);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppTheme.primary))
                : const Text('Save',
                    style: TextStyle(
                        color: AppTheme.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Full Name'),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: AppTheme.textLight),
              decoration: const InputDecoration(
                hintText: 'Your full name',
                prefixIcon:
                    Icon(Icons.person_outline, color: AppTheme.textMuted),
              ),
            ),
            const SizedBox(height: 20),
            const _Label('Bio'),
            const SizedBox(height: 8),
            TextField(
              controller: _bioCtrl,
              maxLines: 4,
              style: const TextStyle(color: AppTheme.textLight),
              decoration: const InputDecoration(
                hintText: 'Tell others about yourself...',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.notes, color: AppTheme.textMuted),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const _Label('What do you want to learn?'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _goalCtrl,
                    style: const TextStyle(color: AppTheme.textLight),
                    onSubmitted: (_) => _addGoal(),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Python, Design...',
                      prefixIcon: Icon(Icons.add_circle_outline,
                          color: AppTheme.textMuted),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addGoal,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(56, 52),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_goals.isEmpty)
              const Text('No learning goals yet',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _goals
                    .map((g) => Chip(
                          label: Text(g,
                              style:
                                  const TextStyle(color: AppTheme.textLight)),
                          backgroundColor: AppTheme.surface,
                          deleteIcon: const Icon(Icons.close,
                              size: 16, color: AppTheme.textMuted),
                          onDeleted: () => _removeGoal(g),
                        ))
                    .toList(),
              ),
            const SizedBox(height: 36),
            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.dark))
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
            fontSize: 15));
  }
}
