// lib/repositories/auth_repository.dart
import 'package:dio/dio.dart';
import '../services/api_client.dart';

class AuthRepository {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post(
      '/login',
      data: {'email': email, 'password': password},
    );
    return res.data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String imagePath,
  }) async {
    final formData = FormData.fromMap({
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'image': await MultipartFile.fromFile(imagePath, filename: 'avatar.jpg'),
    });
    final res = await _dio.post('/register', data: formData);
    return res.data;
  }
}
