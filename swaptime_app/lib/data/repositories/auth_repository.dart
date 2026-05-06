import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../providers/api_client.dart';
import '../../utils/constants.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _dio = ApiClient.instance;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final token = res.data['token']?.toString();
    final userData = res.data['user'];

    if (token == null) {
      throw Exception('No token received from server');
    }

    if (userData == null || userData is! Map<String, dynamic>) {
      throw Exception('Invalid user data received');
    }

    await _saveSession(token, userData);
    return res.data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String bio = '',
    List<String> learningGoals = const [],
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'bio': bio,
      'learningGoals': learningGoals,
    });

    final token = res.data['token']?.toString();
    final userData = res.data['user'];

    if (token == null) {
      throw Exception('No token received from server');
    }

    if (userData == null || userData is! Map<String, dynamic>) {
      throw Exception('Invalid user data received');
    }

    await _saveSession(token, userData);
    return res.data;
  }

  Future<void> _saveSession(String token, Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setString(AppConstants.userKey, _encodeUserData(userData));
  }

  String _encodeUserData(Map<String, dynamic> userData) {
    final safeData = Map<String, dynamic>.from(userData);
    safeData.remove('password');
    return jsonEncode(safeData);
  }

  // ✅ Make sure this method exists
  Future<UserModel?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(AppConstants.userKey);

    if (userJson == null) return null;

    try {
      final userData = jsonDecode(userJson) as Map<String, dynamic>;
      return UserModel.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }
}
