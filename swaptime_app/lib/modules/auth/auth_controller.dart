import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/models/user_model.dart';
import '../../app/routes.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final _authRepo = AuthRepository();
  final _userRepo = UserRepository();

  final isLoading = false.obs;
  final currentUser = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    if (await _authRepo.isLoggedIn()) {
      try {
        currentUser.value = await _userRepo.getMe();
        Get.offAllNamed(AppRoutes.home);
      } catch (_) {
        await _authRepo.logout();
      }
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final data = await _authRepo.login(email, password);
      currentUser.value = UserModel.fromJson(data['user']);
      Get.offAllNamed(AppRoutes.home);
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Login failed';
      Get.snackbar('Error', msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String bio = '',
  }) async {
    try {
      isLoading.value = true;
      final data = await _authRepo.register(
          name: name, email: email, password: password, bio: bio);
      currentUser.value = UserModel.fromJson(data['user']);
      Get.offAllNamed(AppRoutes.home);
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Registration failed';
      Get.snackbar('Error', msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshUser() async {
    try {
      currentUser.value = await _userRepo.getMe();
    } catch (e) {
      print('Failed to refresh user: $e');
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}
