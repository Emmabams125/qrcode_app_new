import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qrcode_app/resources/Screens/auth/login_screen.dart';
import 'package:qrcode_app/resources/widgets/register_form.dart';

import '../../../style/colours.dart';
import '../../../style/text.dart';
import '../../widgets/qrattend_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const path = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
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
                Text('Hello!', style: AppTextStyles.headline(context)),
                Text(
                  'Register with your details below',
                  style: AppTextStyles.subtitle(context),
                ),
                const SizedBox(height: 40),
                const RegisterForm(),
                const Gap(30),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: "have an account?",
                      style: AppTextStyles.body(context),
                      children: [
                        TextSpan(
                          text: 'Login here',
                          style: AppTextStyles.linkText(context),
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () => Get.toNamed(LoginScreen.path),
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
