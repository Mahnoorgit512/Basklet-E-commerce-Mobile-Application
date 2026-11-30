
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    await _googleSignIn.initialize(
      clientId: kIsWeb
          ? '854946410699-oempkulon0hvi9a60ck6a9mvq31qhft4.apps.googleusercontent.com'
          : null,
      serverClientId: kIsWeb
          ? null
          : '854946410699-oempkulon0hvi9a60ck6a9mvq31qhft4.apps.googleusercontent.com',
    );

    _initialized = true;
  }

  // Android sign-in
  static Future<Map<String, dynamic>> signIn() async {
    await initialize();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw Exception('Use the Google sign-in button provided by Google on Web.');
    }

    final account = await _googleSignIn.authenticate();
    final idToken = account.authentication.idToken;

    if (idToken == null) {
      throw Exception('Google did not provide an ID token.');
    }

    return signInWithIdToken(idToken);
  }

  // Shared method for Android and Web
  static Future<Map<String, dynamic>> signInWithIdToken(
      String idToken,
      ) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_token': idToken}),
    ).timeout(const Duration(seconds: 20));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'access_token',
        data['access_token'],
      );

      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['detail'] ?? 'Google sign-in failed.',
    );
  }
}
