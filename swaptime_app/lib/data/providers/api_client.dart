import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swaptime_app/utils/constants.dart';

class ApiClient {
  static Dio? _dio;

  static Dio get instance {
    _dio ??= _createDio();
    return _dio!;
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    // Add request logging
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      requestHeader: false,
      responseHeader: false,
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.tokenKey);
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        print('🌐 ${options.method} ${options.path}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (error, handler) {
        print('❌ Error: ${error.requestOptions.path}');

        // ✅ Parse backend error message
        String userMessage = 'Network error occurred';

        if (error.response != null) {
          final statusCode = error.response?.statusCode;
          final data = error.response?.data;

          // Backend sends: { "message": "error description" }
          if (data is Map && data.containsKey('message')) {
            userMessage = data['message'].toString();
          } else if (data is String) {
            userMessage = data;
          } else if (statusCode == 401) {
            userMessage = 'Session expired. Please login again.';
            _handleLogout();
          } else if (statusCode == 403) {
            userMessage = 'You don\'t have permission';
          } else if (statusCode == 404) {
            userMessage = 'Not found';
          } else if (statusCode == 500) {
            userMessage = 'Server error. Please try again.';
          }
        } else if (error.type == DioExceptionType.connectionTimeout) {
          userMessage = 'Connection timeout. Check your internet.';
        } else if (error.type == DioExceptionType.connectionError) {
          userMessage = 'No internet connection.';
        }

        // ✅ Replace with user-friendly message
        handler.reject(DioException(
          requestOptions: error.requestOptions,
          response: error.response,
          type: error.type,
          error: userMessage,
          message: userMessage,
        ));
      },
    ));

    return dio;
  }

  static void _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);

    // Avoid infinite loop - don't redirect if already on auth screen
    final currentRoute = Get.currentRoute;
    if (currentRoute != '/login' && currentRoute != '/register') {
      Get.offAllNamed('/login');
    }
  }
}
