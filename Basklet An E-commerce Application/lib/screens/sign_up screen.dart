import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import '../services/google_auth_service.dart';
import '../seller/services/seller_service.dart';

const Color _authPrimary = Color(0xFF7C3DB5);
const Color _authDark = Color(0xFF54218B);
const Color _authBorder = Color(0xFFDCC5F2);
const Color _authMuted = Color(0xFF81758F);

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  String _accountType = 'buyer';
  bool _argumentLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_argumentLoaded) {
      final argument = ModalRoute.of(context)?.settings.arguments;

      if (argument is String &&
          (argument == 'buyer' || argument == 'seller')) {
        _accountType = argument;
      }

      _argumentLoaded = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _changeAccountType(String value) {
    if (_loading || _accountType == value) return;

    setState(() {
      _accountType = value;
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _formKey.currentState?.reset();
    });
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

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await AuthService.registerUser(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Account created successfully! Please sign in.',
          ),
          backgroundColor: _authPrimary,
        ),
      );

      Navigator.pushReplacementNamed(
        context,
        '/login',
        arguments: _accountType,
      );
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

  Future<void> _handleGoogleAuthentication(
      Map<String, dynamic> response,
      ) async {
    final user = Map<String, dynamic>.from(response['user']);

    if (!mounted) return;

    if (_accountType == 'buyer') {
      Navigator.pushReplacementNamed(
        context,
        '/home',
        arguments: user,
      );
      return;
    }

    try {
      final application = await SellerService.getMyApplication();

      if (!mounted) return;

      final status =
      application['status']?.toString().toLowerCase();

      if (status == 'approved') {
        Navigator.pushReplacementNamed(
          context,
          '/seller/dashboard',
          arguments: user,
        );
      } else {
        Navigator.pushReplacementNamed(
          context,
          '/seller/application-status',
        );
      }
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().toLowerCase();

      if (message.contains('404') ||
          message.contains('not found')) {
        Navigator.pushReplacementNamed(
          context,
          '/seller/application',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.toString().replaceFirst('Exception: ', ''),
            ),
          ),
        );
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      setState(() => _loading = true);

      final response = await GoogleAuthService.signIn();

      if (!mounted) return;

      await _handleGoogleAuthentication(
        Map<String, dynamic>.from(response),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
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

      await _handleGoogleAuthentication(
        Map<String, dynamic>.from(response),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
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
              'Create Account',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _authDark,
                letterSpacing: -0.7,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              _accountType == 'seller'
                  ? 'Create your Basklet seller account'
                  : 'Join millions of happy shoppers',
              style: const TextStyle(
                fontSize: 14,
                color: _authMuted,
              ),
            ),

            const SizedBox(height: 29),

            const Text(
              'Create account as',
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
              hint: 'Full Name',
              icon: Icons.person_outline_rounded,
              controller: _nameController,
              validator: (v) =>
              (v == null || v.trim().isEmpty)
                  ? 'Enter your full name'
                  : null,
            ),

            const SizedBox(height: 17),

            AuthTextField(
              hint: 'Email Address',
              icon: Icons.mail_outline_rounded,
              controller: _emailController,
              typeKeyboard: TextInputType.emailAddress,
              validator: (v) {
                final value = v?.trim() ?? '';

                if (value.isEmpty) return 'Enter your email';

                if (!value.contains('@') ||
                    !value.contains('.')) {
                  return 'Enter a valid email';
                }

                return null;
              },
            ),

            const SizedBox(height: 17),

            AuthTextField(
              hint: 'Password',
              icon: Icons.lock_outline_rounded,
              controller: _passwordController,
              isPassword: true,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Create a password';
                }

                if (v.length < 8) {
                  return 'Use at least 8 characters';
                }

                return null;
              },
            ),

            const SizedBox(height: 25),

            PrimaryButton(
              label: _accountType == 'seller'
                  ? 'Create Seller Account'
                  : 'Sign Up',
              onPressed: _signUp,
              loading: _loading,
            ),

            const SizedBox(height: 19),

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
                  'Already have an account?',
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
                      '/login',
                      arguments: _accountType,
                    );
                  },
                  child: const Text(
                    'Sign In',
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