import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:qrcode_app/resources/widgets/qrattend_logo.dart';
import 'package:qrcode_app/services/route_names.dart';
import 'package:qrcode_app/style/colours.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    //  Initialize fade animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    _navigate(); // call navigation logic
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 4));

    var box = await Hive.openBox('authBox');
    final token = box.get('token');
    final role = box.get('role');
    if (token != null && token.isNotEmpty) {
      if (role == 'lecturer') {
        Get.offAllNamed(Routes.lecturerBottomNavBar);
      } else {
        Get.offAllNamed(Routes.bottomNavBar); // student section
      }
    } else {
      Get.offAllNamed(Routes.login);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colours.backgroundLightGrey,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: const Center(
          child: QrattendLogo(), // your logo widget
        ),
      ),
    );
  }
}
