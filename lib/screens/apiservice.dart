import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // Change this to your backend URL
  static const String baseUrl = 'http://localhost:5000/api';
  static const _storage = FlutterSecureStorage();

  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: 'auth_token');
  }

  static Map<String, String> _headers({bool auth = false, String? token}) {
    final headers = {'Content-Type': 'application/json'};
    if (auth && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ─── Auth Endpoints ────────────────────────────────────────────────────────

  static Future<ApiResponse> signup({
    required String username,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/signup'),
            headers: _headers(),
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
              'phone': phone,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      return ApiResponse(
        success: response.statusCode == 201,
        message: data['message'] ?? 'Unknown error',
        data: data,
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error. Please check your network.',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> activateAccount({
    required String email,
    required String code,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/activate'),
            headers: _headers(),
            body: jsonEncode({'email': email, 'code': code}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      return ApiResponse(
        success: response.statusCode == 200,
        message: data['message'] ?? 'Unknown error',
        data: data,
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error. Please check your network.',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> resendActivationCode({
    required String email,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/resend-code'),
            headers: _headers(),
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      return ApiResponse(
        success: response.statusCode == 200,
        message: data['message'] ?? 'Unknown error',
        data: data,
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error. Please check your network.',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: _headers(),
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['token'] != null) {
        await saveToken(data['token']);
      }

      return ApiResponse(
        success: response.statusCode == 200,
        message: data['message'] ?? 'Unknown error',
        data: data,
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error. Please check your network.',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse> logout() async {
    await clearToken();
    return ApiResponse(success: true, message: 'Logged out', statusCode: 200);
  }
}

class ApiResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final int statusCode;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    required this.statusCode,
  });
}
