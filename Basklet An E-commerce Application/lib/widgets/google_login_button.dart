
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'auth_widgets.dart';
import 'google_web_button.dart';

class GoogleLoginButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Future<void> Function(String idToken) onWebIdToken;

  const GoogleLoginButton({
    super.key,
    required this.onPressed,
    required this.onWebIdToken,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return GoogleWebButton(
        onIdToken: onWebIdToken,
      );
    }

    return SocialButton(
      leading: const GoogleGIcon(),
      label: 'Continue with Google',
      onPressed: onPressed,
    );
  }
}

class GoogleGIcon extends StatelessWidget {
  const GoogleGIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.w800,
        color: Color(0xFF4285F4),
        height: 1,
      ),
    );
  }
}
