
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiService {
  static Future<Map<String, String>> _headers({
    bool requiresAuth = true,
    bool isAdmin = false,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    if (requiresAuth) {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString(
        isAdmin ? 'admin_access_token' : 'access_token',
      );

      if (token == null || token.isEmpty) {
        throw Exception('Please log in first.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = {'detail': 'Invalid server response.'};
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    if (response.statusCode == 401) {
      throw Exception('Session expired. Please log in again.');
    }

    if (data is Map) {
      throw Exception(data['detail'] ?? 'Request failed.');
    }

    throw Exception(
      'Request failed with status ${response.statusCode}.',
    );
  }

  // ==================== IMAGE UPLOAD ====================

  static Future<dynamic> uploadFile(
      String endpoint, {
        required Uint8List bytes,
        required String filename,
        required String contentType,
        String fieldName = 'file',
        bool isAdmin = false,
      }) async {
    final headers = await _headers(isAdmin: isAdmin);

    // MultipartRequest sets its own Content-Type boundary.
    headers.remove('Content-Type');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
    );

    request.headers.addAll(headers);

    request.files.add(
      http.MultipartFile.fromBytes(
        fieldName,
        bytes,
        filename: filename,
        contentType: MediaType.parse(contentType),
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }

  // ==================== GET ====================

  static Future<dynamic> get(
      String endpoint, {
        bool requiresAuth = true,
        bool isAdmin = false,
      }) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(
        requiresAuth: requiresAuth,
        isAdmin: isAdmin,
      ),
    ).timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // ==================== POST ====================

  static Future<dynamic> post(
      String endpoint, {
        Map<String, dynamic>? body,
        bool requiresAuth = true,
        bool isAdmin = false,
      }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(
        requiresAuth: requiresAuth,
        isAdmin: isAdmin,
      ),
      body: jsonEncode(body ?? {}),
    ).timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // ==================== PUT ====================

  static Future<dynamic> put(
      String endpoint, {
        Map<String, dynamic>? body,
        bool isAdmin = false,
      }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(isAdmin: isAdmin),
      body: jsonEncode(body ?? {}),
    ).timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // ==================== PATCH ====================

  static Future<dynamic> patch(
      String endpoint, {
        Map<String, dynamic>? body,
        bool isAdmin = false,
      }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(isAdmin: isAdmin),
      body: jsonEncode(body ?? {}),
    ).timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // ==================== DELETE ====================

  static Future<dynamic> delete(
      String endpoint, {
        bool isAdmin = false,
      }) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(isAdmin: isAdmin),
    ).timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }
}
