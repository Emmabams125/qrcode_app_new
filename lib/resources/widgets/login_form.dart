import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:qrcode_app/resources/miniwidgets/vertical_label_field.dart';
import 'package:qrcode_app/style/text.dart';
import '../../controllers/auth_controllers.dart';
import 'custom_app_button.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final obscurePasswordNotifier = ValueNotifier(true);
  final AuthController authController = Get.put(AuthController());

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    obscurePasswordNotifier.dispose();
    super.dispose();
  }

  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) return;

    await authController.loginUser(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Obx(
        () => Column(
          children: [
            VerticalLabelField(
              controller: emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w500,
                color: const Color(0xFF11183C),
              ),
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: Colors.grey,
                ),
                hintText: "Email address",
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.grey, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (val) => val!.isEmpty ? "Email is required" : null,
            ),

            const Gap(20),

            /// 🔒 Password Field
            ValueListenableBuilder(
              valueListenable: obscurePasswordNotifier,
              builder: (_, obscurePassword, __) {
                return VerticalLabelField(
                  label: 'Password',
                  controller: passwordController,
                  obscureText: obscurePassword,
                  keyboardType: TextInputType.visiblePassword,
                  style: GoogleFonts.bricolageGrotesque(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF11183C),
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                    hintText: "Enter your password",
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.grey,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: GestureDetector(
                      onTap:
                          () =>
                              obscurePasswordNotifier.value =
                                  !obscurePasswordNotifier.value,
                      child: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  validator:
                      (val) => val!.isEmpty ? "Password is required" : null,
                );
              },
            ),

            const Gap(20),

            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {},
                child: Text(
                  'Forgot Password?',
                  style: AppTextStyles.linkText(context),
                ),
              ),
            ),

            const Gap(30),

            ///  Login Button
            CustomAppButton(
              onTap: submitForm,
              text: authController.isLoading.value ? "Loading..." : "Login",
              isLoading: authController.isLoading.value,
            ),
          ],
        ),
      ),
    );
  }
}
