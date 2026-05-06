import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../data/repositories/skill_repository.dart';
import '../../data/models/teacher_card.dart';

class HomeController extends GetxController {
  final _skillRepo = SkillRepository();

  final isLoading = false.obs;
  final skillCards = <TeacherCard>[].obs;
  final categories = <String>[].obs;
  final selectedCategory = Rxn<String>();
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadSkills();
  }

  Future<void> loadCategories() async {
    try {
      categories.value = await _skillRepo.getCategories();
    } catch (_) {}
  }

  Future<void> loadSkills({String? q, String? category}) async {
    try {
      isLoading.value = true;
      final cards = await _skillRepo.getAllSkills(
        q: q?.isNotEmpty == true ? q : null,
        category: category,
      );
      skillCards.value = cards;
    } on DioException catch (e) {
      Get.snackbar(
          'Error', e.response?.data['message'] ?? 'Failed to load skills',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  void onSearch(String q) {
    searchQuery.value = q;
    loadSkills(q: q, category: selectedCategory.value);
  }

  void onCategorySelected(String? cat) {
    selectedCategory.value = cat;
    loadSkills(q: searchQuery.value, category: cat);
  }
}
