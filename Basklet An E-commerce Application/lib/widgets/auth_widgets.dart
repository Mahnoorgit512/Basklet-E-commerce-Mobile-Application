
import 'package:flutter/material.dart';
import 'google_login_button.dart';

const Color kPrimary = Color(0xFF7C3DB5);
const Color kInk = Color(0xFF54218B);
const Color kMuted = Color(0xFF81758F);
const Color kLavender = Color(0xFFF0E5FF);
const Color kBorder = Color(0xFFDCC5F2);
const Color kBackground = Color(0xFFFBF9FE);

// Auth Scaffold - Responsive and Scrollable
class AuthScaffold extends StatelessWidget {
  final Widget child;

  const AuthScaffold({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0E5FF),
              Color(0xFFFBF9FE),
              Colors.white,
            ],
            stops: [0.0, 0.38, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;

              final horizontalPadding = screenWidth < 360
                  ? 16.0
                  : screenWidth < 600
                  ? 20.0
                  : 24.0;

              final contentWidth = screenWidth > 600
                  ? 480.0
                  : double.infinity;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: contentWidth,
                    ),
                    child: child,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Auth Logo
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF9B65CE),
                Color(0xFF7C3DB5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: kPrimary.withValues(alpha: 0.20),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: 58,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Basklet',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: kInk,
          ),
        ),
      ],
    );
  }
}

// Auth Text Field
class AuthTextField extends StatefulWidget {
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType typeKeyboard;
  final String? Function(String?)? validator;

  const AuthTextField({
    super.key,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.typeKeyboard = TextInputType.text,
    this.validator,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _hidden = true;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: 1.3),
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.typeKeyboard,
      obscureText: widget.isPassword && _hidden,
      validator: widget.validator,
      style: const TextStyle(
        fontSize: 15,
        color: kInk,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(
          color: kMuted,
          fontSize: 14,
        ),
        prefixIcon: Icon(
          widget.icon,
          color: kPrimary,
          size: 22,
        ),
        suffixIcon: widget.isPassword
            ? IconButton(
          tooltip: _hidden ? 'Show Password' : 'Hide Password',
          icon: Icon(
            _hidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: kMuted,
            size: 22,
          ),
          onPressed: () {
            setState(() => _hidden = !_hidden);
          },
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
        ),
        enabledBorder: _border(kBorder),
        focusedBorder: _border(kPrimary),
        errorBorder: _border(Colors.red.shade400),
        focusedErrorBorder: _border(Colors.red.shade400),
      ),
    );
  }
}

// Primary Button
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: kPrimary.withValues(alpha: 0.6),
          elevation: 3,
          shadowColor: kPrimary.withValues(alpha: 0.20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: loading
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white,
          ),
        )
            : Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// Divider
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: kBorder,
            thickness: 1,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or',
            style: TextStyle(
              color: kMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: kBorder,
            thickness: 1,
          ),
        ),
      ],
    );
  }
}

// Social Button - Responsive
class SocialButton extends StatelessWidget {
  final Widget leading;
  final String label;
  final VoidCallback onPressed;

  const SocialButton({
    super.key,
    required this.leading,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(
            color: kBorder,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Center(
                child: leading,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kInk,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Social Buttons
class SocialButtons extends StatelessWidget {
  final VoidCallback onGooglePressed;
  final Future<void> Function(String idToken) onWebIdToken;

  const SocialButtons({
    super.key,
    required this.onGooglePressed,
    required this.onWebIdToken,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GoogleLoginButton(
          onPressed: onGooglePressed,
          onWebIdToken: onWebIdToken,
        ),
        const SizedBox(height: 12),
        SocialButton(
          leading: const Icon(
            Icons.apple,
            color: Colors.black,
            size: 24,
          ),
          label: 'Continue with Apple',
          onPressed: () {},
        ),
      ],
    );
  }
}
