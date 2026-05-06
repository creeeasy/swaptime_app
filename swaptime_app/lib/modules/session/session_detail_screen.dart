import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/models/session_model.dart';
import '../../app/routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';
import '../auth/auth_controller.dart';

class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({super.key});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  final _repo = SessionRepository();
  late SessionModel session;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // ✅ Removed debug print
    session = Get.arguments as SessionModel;
  }

  bool get _isTeacher =>
      session.teacher?.id == Get.find<AuthController>().currentUser.value?.id;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      final updated = await _repo.confirmSession(session.id);
      if (mounted) {
        setState(() => session = updated);
        Get.snackbar('Confirmed!', 'Session confirmed',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 2));
      }
    } catch (_) {
      if (mounted) {
        Get.snackbar('Error', 'Could not confirm',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 2));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _complete() async {
    setState(() => _loading = true);
    try {
      await _repo.completeSession(session.id);
      await Get.find<AuthController>().refreshUser();
      if (mounted) {
        Get.offNamed(AppRoutes.review, arguments: session);
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', 'Could not complete session',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 2));
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _cancel() async {
    final confirm = await Get.defaultDialog<bool>(
      title: 'Cancel Session?',
      middleText: 'Are you sure you want to cancel?',
      backgroundColor: AppTheme.darkCard,
      titleStyle: const TextStyle(color: AppTheme.textLight),
      middleTextStyle: const TextStyle(color: AppTheme.textMuted),
      textConfirm: 'Yes, Cancel',
      textCancel: 'Keep',
      confirmTextColor: Colors.white,
      buttonColor: AppTheme.error,
      onConfirm: () => Get.back(result: true),
      onCancel: () => Get.back(result: false),
    );
    if (confirm != true) return;

    setState(() => _loading = true);
    try {
      final updated = await _repo.cancelSession(session.id);
      if (mounted) {
        setState(() => session = updated);
        Get.snackbar('Cancelled', 'Session has been cancelled',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 2));
      }
    } catch (_) {
      if (mounted) {
        Get.snackbar('Error', 'Could not cancel session',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 2));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final other = _isTeacher ? session.learner : session.teacher;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Detail')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Status banner
          _StatusBanner(session.status),
          const SizedBox(height: 20),

          // Skill title
          Text(session.skill,
              style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('${session.durationHours}h session',
              style: const TextStyle(color: AppTheme.textMuted)),

          const SizedBox(height: 20),
          const Divider(color: AppTheme.surface),
          const SizedBox(height: 16),

          // Other participant
          GestureDetector(
            onTap: () {
              if (other != null) {
                Get.toNamed(AppRoutes.publicProfile, arguments: {
                  'userId': other.id,
                });
              }
            },
            child: Row(
              children: [
                UserAvatar(
                    url: other?.avatar ?? '',
                    name: other?.name ?? '?',
                    radius: 24),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_isTeacher ? 'Student' : 'Teacher',
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 12)),
                      Text(other?.name ?? 'Unknown',
                          style: const TextStyle(
                              color: AppTheme.textLight,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      if ((other?.rating ?? 0) > 0)
                        Row(children: [
                          const Icon(Icons.star,
                              color: AppTheme.primary, size: 14),
                          const SizedBox(width: 4),
                          Text(' ${other!.rating}',
                              style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 12)),
                        ]),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppTheme.textMuted, size: 20),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _InfoRow(Icons.event,
              DateFormat('EEEE, MMM d yyyy').format(session.scheduledAt)),
          const SizedBox(height: 10),
          _InfoRow(Icons.access_time,
              DateFormat('HH:mm').format(session.scheduledAt)),
          const SizedBox(height: 10),
          _InfoRow(Icons.hourglass_bottom,
              '${session.durationHours} hours · ${session.creditsTransferred} minutes of time'),
          if (session.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoRow(Icons.notes, session.notes),
          ],

          const SizedBox(height: 32),

          // Action buttons
          if (!session.isCompleted && !session.isCancelled) ...[
            // Teacher actions
            if (_isTeacher && session.isPending)
              ElevatedButton(
                onPressed: _loading ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: _loading && _loading
                    ? _loader()
                    : const Text('Confirm Session'),
              ),

            // Complete button (confirmed sessions)
            if (session.isConfirmed)
              ElevatedButton(
                onPressed: _loading ? null : _complete,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: _loading ? _loader() : const Text('Mark as Completed'),
              ),

            const SizedBox(height: 12),
            if (!session.isCancelled)
              OutlinedButton(
                onPressed: _loading ? null : _cancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.error,
                  side: const BorderSide(color: AppTheme.error),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Cancel Session'),
              ),
          ],

          // Review prompt
          if (session.isCompleted)
            ElevatedButton.icon(
              onPressed: () =>
                  Get.toNamed(AppRoutes.review, arguments: session),
              icon: const Icon(Icons.star_outline),
              label: const Text('Leave a Review'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _loader() => const SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.dark));
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 18),
        const SizedBox(width: 12),
        Expanded(
            child:
                Text(text, style: const TextStyle(color: AppTheme.textLight))),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String status;

  const _StatusBanner(this.status);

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
        return 'CONFIRMED';
      case 'completed':
        return 'COMPLETED';
      case 'cancelled':
        return 'CANCELLED';
      default:
        return 'PENDING';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(_displayText,
            style: TextStyle(
                color: _color, fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
    );
  }
}
