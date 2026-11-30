
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/google_auth_service.dart';
import 'auth_widgets.dart';

class GoogleWebButton extends StatefulWidget {
  final Future<void> Function(String idToken) onIdToken;

  const GoogleWebButton({
    super.key,
    required this.onIdToken,
  });

  @override
  State<GoogleWebButton> createState() => _GoogleWebButtonState();
}

class _GoogleWebButtonState extends State<GoogleWebButton> {
  StreamSubscription<GoogleSignInAuthenticationEvent>?
  _subscription;

  bool _initializing = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _initializeGoogle();
  }

  Future<void> _initializeGoogle() async {
    try {
      await GoogleAuthService.initialize();

      _subscription =
          GoogleSignIn.instance.authenticationEvents.listen(
                (event) async {
              if (event is GoogleSignInAuthenticationEventSignIn) {
                final idToken = event.user.authentication.idToken;

                if (idToken != null && mounted) {
                  setState(() => _loading = true);

                  try {
                    await widget.onIdToken(idToken);
                  } finally {
                    if (mounted) {
                      setState(() => _loading = false);
                    }
                  }
                }
              }
            },
          );
    } catch (e) {
      debugPrint('Google initialization error: $e');
    } finally {
      if (mounted) {
        setState(() => _initializing = false);
      }
    }
  }

  Future<void> _signIn() async {
    if (_initializing || _loading) return;

    try {
      setState(() => _loading = true);

      await GoogleSignIn.instance.authenticate();
    } catch (e) {
      debugPrint('Google Web sign-in error: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google sign-in failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _initializing || _loading ? null : _signIn,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: kInk,
          side: const BorderSide(
            color: kBorder,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'G',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFFDB4437),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _loading ? 'Signing in...' : 'Continue with Google',
              style: const TextStyle(
                color: kInk,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
