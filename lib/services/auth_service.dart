import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'network_constants.dart';
import 'package:http_parser/http_parser.dart';

class AuthService {
  // REGISTER USER
  static Future<http.Response> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    required File profileImage,
  }) async {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("${NetworkConstants.baseUrl}/register"),
    );

    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['phone'] = phone;
    request.fields['role'] = role;

    // 🔹 Change field name to match backend
    request.files.add(
      await http.MultipartFile.fromPath(
        'image',
        profileImage.path,
        contentType: MediaType('image', 'jpeg'), // or 'png' if your file is PNG
      ),
    );

    var streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

  // LOGIN USER
  static Future<http.Response> loginUser({
    required String email,
    required String password,
  }) async {
    return await http.post(
      Uri.parse("${NetworkConstants.baseUrl}/login"),
      headers: NetworkConstants.headers,
      body: jsonEncode({"email": email, "password": password}),
    );
  }
}
