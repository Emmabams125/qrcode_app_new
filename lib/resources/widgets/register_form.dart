import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qrcode_app/resources/widgets/custom_app_button.dart';
import '../../controllers/auth_controllers.dart';
import '../miniwidgets/vertical_label_field.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final roleController = TextEditingController();

  final obscurePasswordNotifier = ValueNotifier(true);
  final obscureConfirmPasswordNotifier = ValueNotifier(true);

  final AuthController authController = Get.put(AuthController());

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    roleController.dispose();
    obscurePasswordNotifier.dispose();
    obscureConfirmPasswordNotifier.dispose();
    super.dispose();
  }

  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) return;

    if (authController.pickedFile.value == null) {
      Get.snackbar("Error", "Please select a profile image");
      return;
    }

    try {
      // Add timeout for network call
      await authController
          .registerUser(
            name: nameController.text.trim(),
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
            phone: phoneController.text.trim(),
            role: roleController.text.trim(),
            profileImage: authController.pickedFile.value!,
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException(
                "Request timed out. Please check your internet connection.",
              );
            },
          );

      // Clear inputs only after success
      nameController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
      phoneController.clear();
      roleController.clear();
      authController.pickedFile.value = null;
    } on TimeoutException catch (e) {
      Get.snackbar("Timeout", e.message ?? "The request took too long.");
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          /// Profile image
          Obx(() {
            File? image = authController.pickedFile.value;
            return CircleAvatar(
              radius: 50,
              backgroundImage: image != null ? FileImage(image) : null,
              child: image == null ? const Icon(Icons.person, size: 50) : null,
            );
          }),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: authController.pickImageFromCamera,
                icon: const Icon(Icons.camera_alt),
              ),
              IconButton(
                onPressed: authController.pickImageFromGallery,
                icon: const Icon(Icons.photo_library),
              ),
            ],
          ),
          const SizedBox(height: 20),

          /// Name
          VerticalLabelField(
            controller: nameController,
            style: GoogleFonts.bricolageGrotesque(
              fontWeight: FontWeight.w500,
              color: const Color(0xFF11183C),
            ),
            decoration: InputDecoration(
              filled: false,
              prefixIcon: const Icon(Icons.person, color: Colors.grey),
              hintText: "Name",
              hintStyle: const TextStyle(color: Colors.grey),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            keyboardType: TextInputType.emailAddress,
            label: '',
          ),

          /// Email
          VerticalLabelField(
            label: '',
            controller: emailController,
            style: GoogleFonts.bricolageGrotesque(
              fontWeight: FontWeight.w500,
              color: const Color(0xFF11183C),
            ),
            decoration: InputDecoration(
              filled: false,
              prefixIcon: const Icon(Icons.mail, color: Colors.grey),
              hintText: "Email",
              hintStyle: const TextStyle(color: Colors.grey),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          /// Phone
          VerticalLabelField(
            label: '',
            controller: phoneController,
            style: GoogleFonts.bricolageGrotesque(
              fontWeight: FontWeight.w500,
              color: const Color(0xFF11183C),
            ),
            decoration: InputDecoration(
              filled: false,
              prefixIcon: const Icon(Icons.phone, color: Colors.grey),
              hintText: "Phone number",
              hintStyle: const TextStyle(color: Colors.grey),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          /// Role
          /// Role (Dropdown but same UI as VerticalLabelField)
          GestureDetector(
            onTap: () async {
              // show a bottom sheet or dialog to pick role
              final selected = await showModalBottomSheet<String>(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.school, color: Colors.green),
                        title: const Text("Student"),
                        onTap: () => Navigator.pop(context, "student"),
                      ),
                      const Divider(height: 0),
                      ListTile(
                        leading: const Icon(Icons.person, color: Colors.blue),
                        title: const Text("Lecturer"),
                        onTap: () => Navigator.pop(context, "lecturer"),
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                },
              );

              if (selected != null) {
                setState(() {
                  roleController.text = selected;
                });
              }
            },
            child: AbsorbPointer(
              child: VerticalLabelField(
                label: '',
                controller: roleController,
                style: GoogleFonts.bricolageGrotesque(
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF11183C),
                ),
                decoration: InputDecoration(
                  filled: false,
                  prefixIcon: const Icon(Icons.work, color: Colors.grey),
                  hintText: "Select Role",
                  hintStyle: const TextStyle(color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.grey, width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.grey,
                  ),
                ),
                validator:
                    (value) =>
                        value!.isEmpty ? "Please select your role" : null,
              ),
            ),
          ),

          /// Password
          ValueListenableBuilder<bool>(
            valueListenable: obscurePasswordNotifier,
            builder:
                (context, obscure, _) => VerticalLabelField(
                  controller: passwordController,
                  obscureText: obscure,
                  contextPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                    hintText: "Enter your password",
                    hintStyle: const TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.grey,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed:
                          () =>
                              obscurePasswordNotifier.value =
                                  !obscurePasswordNotifier.value,
                    ),
                  ),
                  validator:
                      (value) =>
                          value!.isEmpty ? "Please enter a password" : null,
                  label: '',
                  style: GoogleFonts.bricolageGrotesque(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF11183C),
                  ),
                ),
          ),

          /// Confirm Password
          ValueListenableBuilder<bool>(
            valueListenable: obscurePasswordNotifier,
            builder:
                (context, obscure, _) => VerticalLabelField(
                  controller: confirmPasswordController,
                  obscureText: obscure,
                  contextPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                    hintText: "Confirm your password",
                    hintStyle: const TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.grey,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed:
                          () =>
                              obscurePasswordNotifier.value =
                                  !obscurePasswordNotifier.value,
                    ),
                  ),
                  validator:
                      (value) =>
                          value!.isEmpty
                              ? "Please confirm your password"
                              : null,
                  label: '',
                  style: GoogleFonts.bricolageGrotesque(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF11183C),
                  ),
                ),
          ),

          const SizedBox(height: 30),

          CustomAppButton(onTap: submitForm, text: "Register"),
        ],
      ),
    );
  }
}
