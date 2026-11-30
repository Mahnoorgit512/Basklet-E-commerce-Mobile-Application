
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';

class AuthService {
  // REGISTER
  static Future<Map<String, dynamic>> registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.registerEndpoint}',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
      }),
    ).timeout(const Duration(seconds: 20));

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data['detail'] ?? 'Registration failed');
  }

  // LOGIN
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.loginEndpoint}',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ).timeout(const Duration(seconds: 90));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'access_token',
        data['access_token'],
      );

      return Map<String, dynamic>.from(data);
    }

    throw Exception(data['detail'] ?? 'Login failed');
  }

  // GET LOGGED-IN USER
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('Please log in first');
    }

    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.meEndpoint}',
      ),
      headers: {
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 20));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['detail'] ?? 'Unable to get user information',
    );
  }

  static Future<String> requestPasswordReset({
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.forgotPasswordEndpoint}',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
      }),
    ).timeout(const Duration(seconds: 30));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['message']?.toString() ??
          'If your account exists, a reset code will be sent.';
    }

    throw Exception(
      data['detail'] ?? 'Unable to send password reset code.',
    );
  }

  static Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.resetPasswordEndpoint}',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'otp': otp.trim(),
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      }),
    ).timeout(const Duration(seconds: 30));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['message']?.toString() ??
          'Your password has been reset successfully.';
    }

    throw Exception(
      data['detail'] ?? 'Unable to reset password.',
    );
  }

  // UPLOAD PROFILE IMAGE
  static Future<Map<String, dynamic>> uploadProfileImage({
    required XFile image,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('Please log in first');
    }

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/profile/image',
    );

    final request = http.MultipartRequest('POST', url);

    request.headers['Authorization'] = 'Bearer $token';

    final imageBytes = await image.readAsBytes();

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: image.name,
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['detail'] ?? 'Profile image upload failed',
    );
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
  }
}
