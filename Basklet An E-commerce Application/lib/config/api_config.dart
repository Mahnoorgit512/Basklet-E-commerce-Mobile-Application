
import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://192.168.1.7:8000';
    }

    return 'http://192.168.1.7:8000';
  }

  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return '';
    }

    final path = imagePath.trim();

    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    return '$baseUrl${path.startsWith('/') ? path : '/$path'}';
  }

  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String meEndpoint = '/auth/me';
  static const String googleEndpoint = '/auth/google';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
}
