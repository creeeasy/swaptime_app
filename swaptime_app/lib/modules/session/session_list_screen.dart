import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/models/session_model.dart';
import '../../app/routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/error_retry.dart';
import '../auth/auth_controller.dart'; // ✅ Added import

class SessionListController extends GetxController {
  final _repo = SessionRepository();
  final isLoading = false.obs;
  final hasError = false.obs;
  final sessions = <SessionModel>[].obs;
  final selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      final role = selectedTab.value == 1
          ? 'teacher'
          : selectedTab.value == 2
              ? 'learner'
              : null;
      sessions.value = await _repo.getMySessions(role: role);
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void switchTab(int i) {
    selectedTab.value = i;
    load();
  }
}

class SessionListScreen extends StatelessWidget {
  const SessionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(SessionListController());

    return Scaffold(
      appBar: AppBar(title: const Text('My Sessions')),
      body: Column(
        children: [
          // Tab selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                _TabBtn('All', 0, ctrl),
                const SizedBox(width: 8),
                _TabBtn('Teaching', 1, ctrl),
                const SizedBox(width: 8),
                _TabBtn('Learning', 2, ctrl),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (ctrl.isLoading.value) return const FullScreenLoader();
              if (ctrl.hasError.value) {
                return ErrorRetry(
                    message: 'Could not load sessions', onRetry: ctrl.load);
              }
              if (ctrl.sessions.isEmpty) {
                return const EmptyState(
                  icon: Icons.calendar_today,
                  message: 'No sessions yet',
                );
              }
              return RefreshIndicator(
                onRefresh: ctrl.load,
                color: AppTheme.primary,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ctrl.sessions.length,
                  itemBuilder: (_, i) =>
                      _SessionTile(session: ctrl.sessions[i]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final int index;
  final SessionListController ctrl;

  const _TabBtn(this.label, this.index, this.ctrl);

  @override
  Widget build(BuildContext context) {
    final selected = ctrl.selectedTab.value == index;
    return GestureDetector(
      onTap: () => ctrl.switchTab(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? AppTheme.dark : AppTheme.textLight,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final SessionModel session;

  const _SessionTile({required this.session});

  @override
  Widget build(BuildContext context) {
    final currentUserId = Get.find<AuthController>().currentUser.value?.id;

    // ✅ Show the OTHER person (not yourself)
    final otherPerson = session.teacher?.id == currentUserId
        ? session.learner
        : session.teacher;

    // ✅ Determine role display
    final isTeacher = session.teacher?.id == currentUserId;
    final roleLabel = isTeacher ? 'Teaching' : 'Learning';
    final roleIcon = isTeacher ? Icons.school : Icons.menu_book;

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.sessionDetail, arguments: session),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with role and status
            Row(
              children: [
                // Role icon
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(roleIcon, color: AppTheme.primary, size: 14),
                ),
                const SizedBox(width: 8),
                Text(
                  roleLabel,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
                ),
                const Spacer(),
                _StatusBadge(session.status),
              ],
            ),
            const SizedBox(height: 12),

            // Other person info
            Row(
              children: [
                UserAvatar(
                  url: otherPerson?.avatar ?? '',
                  name: otherPerson?.name ?? '?',
                  radius: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        otherPerson?.name ?? 'Unknown',
                        style: const TextStyle(
                          color: AppTheme.textLight,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      if ((otherPerson?.rating ?? 0) > 0)
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: AppTheme.primary, size: 12),
                            const SizedBox(width: 2),
                            Text(
                              ' ${otherPerson!.rating}',
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Skill
            Text(
              session.skill,
              style: const TextStyle(
                color: AppTheme.primary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Date and duration
            Row(
              children: [
                const Icon(Icons.access_time,
                    color: AppTheme.textMuted, size: 14),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM d · HH:mm').format(session.scheduledAt),
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.hourglass_bottom,
                    color: AppTheme.textMuted, size: 14),
                const SizedBox(width: 4),
                Text(
                  '${session.durationHours}h',
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge(this.status);

  Color get _color {
    switch (status) {
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return AppTheme.success;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.primary;
    }
  }

  String get _displayText {
    switch (status) {
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Text(
        _displayText,
        style: TextStyle(
          color: _color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ✅ Add FullScreenLoader if not exists
class FullScreenLoader extends StatelessWidget {
  const FullScreenLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primary),
    );
  }
}

// ✅ Add EmptyState if not exists
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textMuted, size: 64),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
