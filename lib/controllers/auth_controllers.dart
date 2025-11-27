import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive/hive.dart';
import '../services/auth_service.dart';
import '../services/route_names.dart';

class AuthController extends GetxController {
  final pickedFile = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();
  var isLoading = false.obs;

  ///  Pick image from gallery
  Future<void> pickImageFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      pickedFile.value = File(picked.path);
      print(" Picked image from gallery: ${picked.path}");
    } else {
      print(" No image selected from gallery");
    }
  }

  ///  Pick image from camera
  Future<void> pickImageFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      pickedFile.value = File(picked.path);
      print(" Picked image from camera: ${picked.path}");
    } else {
      print(" No image captured from camera");
    }
  }

  ///  REGISTER USER
  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    required File profileImage,
  }) async {
    try {
      isLoading(true);
      print(" Registering user: name=$name, email=$email, role=$role");

      final response = await AuthService.registerUser(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
        profileImage: profileImage,
      );

      print(" Register response: ${response.statusCode} | ${response.body}");
      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        Get.snackbar(" Success", data['message'] ?? "Registered successfully");
        Get.offAllNamed(Routes.login);
      } else {
        Get.snackbar(" Error", data['message'] ?? "Registration failed");
      }
    } catch (e) {
      print(" Exception during registration: $e");
      Get.snackbar("Error", "Something went wrong: $e");
    } finally {
      isLoading(false);
    }
  }

  ///  LOGIN USER
  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      isLoading(true);
      print(" Logging in user with email=$email");

      final response = await AuthService.loginUser(
        email: email,
        password: password,
      );

      print(" Login response: ${response.statusCode} | ${response.body}");
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['accessToken'];
        if (token == null) {
          Get.snackbar("Error", "No access token returned from server");
          return;
        }

        // Handle both structures safely
        final userData =
            (data['user'] != null && data['user'] is Map) ? data['user'] : data;

        // Check for user ID
        if (userData['_id'] == null) {
          print(" userData missing _id field: $userData");
          Get.snackbar("Error", "Invalid user data returned from server");
          return;
        }

        final box = Hive.box('authBox');
        await box.put('token', token);
        await box.put('user', userData);
        await box.put('userId', userData['_id']);
        await box.put('role', userData['role'] ?? 'student'); //  Save role too

        print(
          " Login success — token, userId & role saved: ${userData['_id']} (${userData['role']})",
        );

        print("Login success — token and userId saved: ${userData['_id']}");
        Get.snackbar("Success", "Login successful!");

        // 🔍 Check role and navigate properly
        final role = userData['role']?.toString().toLowerCase();

        if (role == 'lecturer') {
          Get.offAllNamed(Routes.lecturerBottomNavBar);
        } else if (role == 'student') {
          Get.offAllNamed(Routes.bottomNavBar);
        } else {
          Get.snackbar("Error", "Unknown role: $role");
        }
      } else {
        Get.snackbar("Error", data['message'] ?? "Invalid credentials");
      }
    } catch (e, s) {
      print(" Exception during login: $e\n$s");
      Get.snackbar("Error", "Something went wrong: $e");
    } finally {
      isLoading(false);
    }
  }

  ///  LOGOUT USER
  Future<void> logoutUser() async {
    try {
      final box = Hive.box('authBox');
      await box.clear();
      Get.offAllNamed(Routes.login);
      Get.snackbar("Logged out", "You’ve been successfully logged out.");
    } catch (e) {
      print(" Error logging out: $e");
      Get.snackbar("Error", "Failed to logout: $e");
    }
  }

  ///  Get saved token
  String? get token {
    final box = Hive.box('authBox');
    return box.get('token');
  }

  ///  Get saved user data
  Map<String, dynamic>? get user {
    final box = Hive.box('authBox');
    final userData = box.get('user');
    if (userData == null) return null;
    return Map<String, dynamic>.from(userData);
  }
}
