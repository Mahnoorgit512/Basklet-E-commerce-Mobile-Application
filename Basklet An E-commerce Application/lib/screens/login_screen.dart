import 'package:flutter/material.dart';
import '../widgets/auth_widgets.dart';
import '../services/auth_service.dart';
import '../services/google_auth_service.dart';
import '../seller/services/seller_service.dart';

const Color _authPrimary = Color(0xFF7C3DB5);
const Color _authDark = Color(0xFF54218B);
const Color _authBorder = Color(0xFFDCC5F2);
const Color _authMuted = Color(0xFF81758F);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _accountTypeLoaded = false;
  String _accountType = 'buyer';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_accountTypeLoaded) {
      final argument = ModalRoute.of(context)?.settings.arguments;

      if (argument is String &&
          (argument == 'buyer' || argument == 'seller')) {
        _accountType = argument;
      }

      _accountTypeLoaded = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _changeAccountType(String value) {
    if (_loading || _accountType == value) return;

    setState(() {
      _accountType = value;
      _emailController.clear();
      _passwordController.clear();
      _formKey.currentState?.reset();
    });
  }

  Future<void> _handleAuthenticatedUser(
      Map<String, dynamic> response,
      ) async {
    final user = Map<String, dynamic>.from(response['user']);

    if (_accountType == 'buyer') {
      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        '/home',
        arguments: user,
      );

      return;
    }

    final role = user['role']?.toString().toLowerCase();

    if (role == 'seller') {
      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        '/seller/dashboard',
        arguments: user,
      );

      return;
    }

    try {
      final application = await SellerService.getMyApplication();

      if (!mounted) return;

      final status =
      application['status']?.toString().toLowerCase();

      if (status == 'pending' ||
          status == 'rejected' ||
          status == 'suspended') {
        Navigator.pushReplacementNamed(
          context,
          '/seller/application-status',
        );
      } else if (status == 'approved') {
        Navigator.pushReplacementNamed(
          context,
          '/seller/dashboard',
          arguments: user,
        );
      } else {
        Navigator.pushReplacementNamed(
          context,
          '/seller/application',
        );
      }
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().toLowerCase();

      if (message.contains('not found') ||
          message.contains('404') ||
          message.contains('not submitted')) {
        Navigator.pushReplacementNamed(
          context,
          '/seller/application',
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final response = await AuthService.loginUser(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      final user = Map<String, dynamic>.from(response['user']);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome back, ${user['full_name']}!'),
          backgroundColor: _authPrimary,
        ),
      );

      await _handleAuthenticatedUser(response);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      setState(() => _loading = true);

      final response = await GoogleAuthService.signIn();

      if (!mounted) return;

      final user = Map<String, dynamic>.from(response['user']);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, ${user['full_name']}!'),
          backgroundColor: _authPrimary,
        ),
      );

      await _handleAuthenticatedUser(response);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _signInWithGoogleToken(String idToken) async {
    try {
      setState(() => _loading = true);

      final response =
      await GoogleAuthService.signInWithIdToken(idToken);

      if (!mounted) return;

      final user = Map<String, dynamic>.from(response['user']);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, ${user['full_name']}!'),
          backgroundColor: _authPrimary,
        ),
      );

      await _handleAuthenticatedUser(response);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _accountTypeChip(String label, String value) {
    final selected = _accountType == value;

    return Expanded(
      child: ChoiceChip(
        label: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _authDark,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
        selected: selected,
        onSelected: _loading
            ? null
            : (isSelected) {
          if (isSelected) {
            _changeAccountType(value);
          }
        },
        selectedColor: _authPrimary,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? _authPrimary : _authBorder,
          width: 1.2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 22),

            const Center(child: AuthLogo()),

            const SizedBox(height: 34),

            const Text(
              'Welcome Back',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _authDark,
                letterSpacing: -0.7,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'Sign in to continue your journey',
              style: TextStyle(
                fontSize: 14,
                color: _authMuted,
              ),
            ),

            const SizedBox(height: 27),

            const Text(
              'Continue as',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: _authDark,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _accountTypeChip('Buyer', 'buyer'),
                const SizedBox(width: 12),
                _accountTypeChip('Seller', 'seller'),
              ],
            ),

            const SizedBox(height: 25),

            AuthTextField(
              hint: 'Email or Username',
              icon: Icons.person_outline_rounded,
              controller: _emailController,
              typeKeyboard: TextInputType.emailAddress,
              validator: (v) =>
              (v == null || v.trim().isEmpty)
                  ? 'Enter your email or username'
                  : null,
            ),

            const SizedBox(height: 17),

            AuthTextField(
              hint: 'Password',
              icon: Icons.lock_outline_rounded,
              controller: _passwordController,
              isPassword: true,
              validator: (v) =>
              (v == null || v.isEmpty)
                  ? 'Enter your password'
                  : null,
            ),

            const SizedBox(height: 24),

            PrimaryButton(
              label: 'Sign In',
              onPressed: _signIn,
              loading: _loading,
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _loading
                    ? null
                    : () {
                  Navigator.pushNamed(
                    context,
                    '/forgot-password',
                    arguments: _accountType,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: _authPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 5),

            const OrDivider(),

            const SizedBox(height: 18),

            SocialButtons(
              onGooglePressed: _signInWithGoogle,
              onWebIdToken: _signInWithGoogleToken,
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account?",
                  style: TextStyle(
                    fontSize: 13,
                    color: _authMuted,
                  ),
                ),

                TextButton(
                  onPressed: _loading
                      ? null
                      : () {
                    Navigator.pushReplacementNamed(
                      context,
                      '/signup',
                      arguments: _accountType,
                    );
                  },
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(
                      color: _authPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}