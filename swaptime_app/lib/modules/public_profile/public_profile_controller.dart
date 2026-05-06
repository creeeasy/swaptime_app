import 'package:get/get.dart';
import 'package:swaptime_app/data/models/skill_item.dart';
import '../../data/models/user_model.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/review_repository.dart';

class PublicProfileController extends GetxController {
  final _userRepo = UserRepository();
  final _reviewRepo = ReviewRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final user = Rxn<UserModel>();
  final reviews = <ReviewModel>[].obs;

  late int userId;

  @override
  void onInit() {
    super.onInit();
    userId = Get.arguments['userId'] as int;
    load();
  }

  Future<void> load() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      final results = await Future.wait([
        _userRepo.getUser(userId),
        _reviewRepo.getUserReviews(userId),
      ]);
      user.value = results[0] as UserModel;
      reviews.value = results[1] as List<ReviewModel>;
    } catch (e) {
      hasError.value = true;
      print('Error loading public profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> bookSession(SkillItem skill) async {
    Get.toNamed('/book-session', arguments: {
      'teacher': user.value,
      'skill': skill,
    });
  }
}
