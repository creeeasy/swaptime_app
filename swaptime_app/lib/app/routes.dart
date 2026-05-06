import 'package:get/get.dart';
import '../modules/auth/login/login_screen.dart';
import '../modules/auth/register/register_screen.dart';
import '../modules/home/home_screen.dart';
import '../modules/profile/profile_screen.dart';
import '../modules/public_profile/public_profile_screen.dart';
import '../modules/session/session_detail_screen.dart';
import '../modules/session/session_list_screen.dart';
import '../modules/session/book_session_screen.dart';
import '../modules/session/review_screen.dart';
import '../modules/wallet/wallet_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String publicProfile = '/public-profile';
  static const String sessionDetail = '/session-detail';
  static const String sessionList = '/sessions';
  static const String bookSession = '/book-session';
  static const String review = '/review';
  static const String wallet = '/wallet';

  static final pages = [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: register, page: () => const RegisterScreen()),
    GetPage(name: home, page: () => const HomeScreen()),
    GetPage(name: profile, page: () => const ProfileScreen()),
    GetPage(name: publicProfile, page: () => const PublicProfileScreen()),
    GetPage(name: sessionDetail, page: () => const SessionDetailScreen()),
    GetPage(name: sessionList, page: () => const SessionListScreen()),
    GetPage(name: bookSession, page: () => const BookSessionScreen()),
    GetPage(name: review, page: () => const ReviewScreen()),
    GetPage(name: wallet, page: () => const WalletScreen()),
  ];
}
