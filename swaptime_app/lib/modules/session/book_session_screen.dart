import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/models/skill_item.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';
import '../auth/auth_controller.dart';

class BookSessionScreen extends StatefulWidget {
  const BookSessionScreen({super.key});

  @override
  State<BookSessionScreen> createState() => _BookSessionScreenState();
}

class _BookSessionScreenState extends State<BookSessionScreen> {
  final _repo = SessionRepository();
  final _notes = TextEditingController();
  double _duration = 1.0;
  DateTime _scheduledAt = DateTime.now().add(const Duration(days: 1));
  bool _loading = false;

  late UserModel teacher;
  late SkillItem skill;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map;
    teacher = args['teacher'] as UserModel;
    skill = args['skill'] as SkillItem;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (time == null) return;

    setState(() {
      _scheduledAt =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _book() async {
    final auth = Get.find<AuthController>();
    final cost = (_duration * 60).round();
    final currentBalance = auth.currentUser.value?.timeBalance ?? 0;
    final balanceHours = (currentBalance / 60).toStringAsFixed(1);
    final neededHours = _duration.toStringAsFixed(1);

    if (currentBalance < cost) {
      Get.snackbar(
        'Insufficient Balance',
        'You need $neededHours hours but only have $balanceHours hours available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.error,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    try {
      setState(() => _loading = true);
      await _repo.bookSession(
        teacherId: teacher.id, // ✅ teacher.id is int
        skill: skill.name,
        durationHours: _duration,
        scheduledAt: _scheduledAt,
        notes: _notes.text.trim(),
      );
      Get.back();
      Get.snackbar(
        '✅ Booked!',
        'Session request sent to ${teacher.name}. Waiting for confirmation.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not book session',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.error,
        duration: const Duration(seconds: 3),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cost = (_duration * 60).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Book Session')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Teacher card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  UserAvatar(
                      url: teacher.avatar, name: teacher.name, radius: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(teacher.name,
                            style: const TextStyle(
                                color: AppTheme.textLight,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        if (teacher.rating > 0)
                          Row(children: [
                            const Icon(Icons.star,
                                color: AppTheme.primary, size: 14),
                            const SizedBox(width: 4),
                            Text(' ${teacher.rating}',
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 12)),
                          ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Skill
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: AppTheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(skill.name,
                            style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        Text('${skill.level} · ${skill.category}',
                            style: const TextStyle(color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text('Session Duration',
                style: TextStyle(
                    color: AppTheme.textLight, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [0.5, 1.0, 1.5, 2.0].map((d) {
                final selected = _duration == d;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _duration = d),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary : AppTheme.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${d}h',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color:
                                  selected ? AppTheme.dark : AppTheme.textLight,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            const Text('Date & Time',
                style: TextStyle(
                    color: AppTheme.textLight, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDateTime,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event, color: AppTheme.primary),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('EEE, MMM d yyyy · HH:mm')
                          .format(_scheduledAt),
                      style: const TextStyle(color: AppTheme.textLight),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Notes (optional)',
                style: TextStyle(
                    color: AppTheme.textLight, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _notes,
              maxLines: 3,
              style: const TextStyle(color: AppTheme.textLight),
              decoration: const InputDecoration(
                  hintText: 'What do you want to focus on?'),
            ),

            const SizedBox(height: 28),

            // Cost summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('Session cost:',
                      style: TextStyle(color: AppTheme.textMuted)),
                  const Spacer(),
                  const Icon(Icons.access_time,
                      color: AppTheme.primary, size: 16),
                  const SizedBox(width: 6),
                  Text('${(cost / 60).toStringAsFixed(1)} hours',
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _loading ? null : _book,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.dark))
                  : const Text('Confirm Booking'),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
