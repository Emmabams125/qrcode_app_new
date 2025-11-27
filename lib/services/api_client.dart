// lib/services/api_client.dart
import 'package:dio/dio.dart';

import 'network_constants.dart';

class ApiClient {
  final Dio dio;

  ApiClient()
    : dio = Dio(
        BaseOptions(
          baseUrl: NetworkConstants.baseUrl,
          headers: NetworkConstants.headers,
        ),
      ) {
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
}
