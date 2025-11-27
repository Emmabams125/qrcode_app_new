import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qrcode_app/resources/Screens/auth/register_screen.dart';

import '../../../style/colours.dart';
import '../../../style/text.dart';
import '../../widgets/login_form.dart';
import '../../widgets/qrattend_logo.dart'; //

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const path = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colours.backgroundWhite,
        elevation: 0,
        centerTitle: true,
        title: const QrattendLogo(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
              children: [
                Text('welcome back!', style: AppTextStyles.headline(context)),
                Text(
                  'Sign in with your account details',
                  style: AppTextStyles.subtitle(context),
                ),
                const SizedBox(height: 40),
                const LoginForm(),
                const Gap(30),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account?",
                      style: AppTextStyles.body(context),
                      children: [
                        TextSpan(
                          text: 'Create Account',
                          style: AppTextStyles.linkText(context),
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap =
                                    () => Get.toNamed(RegisterScreen.path),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
