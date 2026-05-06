import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/review_repository.dart'; // ✅ Added import
import '../../data/models/session_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';
import '../auth/auth_controller.dart';
import '../../app/routes.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _repo = ReviewRepository();
  final _comment = TextEditingController();
  int _rating = 5;
  bool _loading = false;
  late SessionModel session;

  @override
  void initState() {
    super.initState();
    session = Get.arguments as SessionModel;
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  bool get _isTeacher =>
      session.teacher?.id == Get.find<AuthController>().currentUser.value?.id;

  // The person being reviewed
  get _reviewee => _isTeacher ? session.learner : session.teacher;

  Future<void> _submit() async {
    if (_comment.text.length > 500) {
      Get.snackbar(
        'Review too long',
        'Please keep your review under 500 characters',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.error,
      );
      return;
    }

    try {
      setState(() => _loading = true);
      await _repo.submitReview(
        sessionId: session.id, // ✅ session.id is int - correct!
        rating: _rating,
        comment: _comment.text.trim(),
      );
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        '⭐ Review submitted!',
        'Thank you for your feedback.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not submit review',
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave a Review'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => Get.offAllNamed(AppRoutes.home),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),

            // Session completed banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.success.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppTheme.success, size: 48),
                  const SizedBox(height: 10),
                  const Text(
                    'Session Completed! 🎉',
                    style: TextStyle(
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Time credits have been transferred.',
                    style: TextStyle(color: AppTheme.success.withOpacity(0.8)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Who are you reviewing?
            UserAvatar(
              url: _reviewee?.avatar ?? '',
              name: _reviewee?.name ?? '?',
              radius: 40,
            ),
            const SizedBox(height: 12),
            Text(
              'How was your session with\n${_reviewee?.name ?? 'them'}?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textLight,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              session.skill,
              style: const TextStyle(color: AppTheme.primary, fontSize: 15),
            ),

            const SizedBox(height: 36),

            // Star rating
            const Text('Rating',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final star = i + 1;
                return GestureDetector(
                  onTap: () => setState(() => _rating = star),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      star <= _rating ? Icons.star : Icons.star_border,
                      color: AppTheme.primary,
                      size: 44,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Text(
              _ratingLabel(),
              style: const TextStyle(
                  color: AppTheme.primary, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 32),

            // Comment
            TextField(
              controller: _comment,
              maxLines: 4,
              style: const TextStyle(color: AppTheme.textLight),
              decoration: InputDecoration(
                hintText: 'Share your experience... (optional)',
                helperText: '${_comment.text.length}/500',
                helperStyle: const TextStyle(color: AppTheme.textMuted),
              ),
              onChanged: (_) => setState(() {}), // ✅ Updates character count
            ),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.dark))
                  : const Text('Submit Review'),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _ratingLabel() {
    switch (_rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent!';
      default:
        return '';
    }
  }
}
