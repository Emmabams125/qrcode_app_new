import 'package:get/get.dart';
import 'package:qrcode_app/resources/Screens/auth/register_screen.dart';
import 'package:qrcode_app/resources/Screens/auth/splash_screen.dart';
import 'package:qrcode_app/resources/Screens/bottom_nav_bar.dart';
import '../resources/Screens/auth/login_screen.dart';

import '../resources/Screens/event_details_screen.dart';
import '../resources/Screens/lecturer_bottom_nav_bar.dart';
import '../resources/Screens/home_screen.dart';
import 'route_names.dart';

class AppPages {
  static final routes = [
    GetPage(name: Routes.splashScreen, page: () => const SplashScreen()),
    GetPage(name: Routes.login, page: () => const LoginScreen()),
    GetPage(name: Routes.register, page: () => const RegisterScreen()),
    GetPage(name: Routes.home, page: () => HomeScreen()),
    GetPage(name: Routes.bottomNavBar, page: () => const BottomNavBar()),
    GetPage(
      name: Routes.lecturerBottomNavBar,
      page: () => const LecturerBottomNavBar(),
    ),
    GetPage(
      name: Routes.eventDetailsPage,
      page: () => const EventDetailsScreen(),
    ),
  ];
}
