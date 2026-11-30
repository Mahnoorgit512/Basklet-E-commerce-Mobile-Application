
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color backgroundColor = Color(0xFFFBF9FE);
  static const Color lavender = Color(0xFFF0E5FF);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _controller.forward();
      _navigateToNextScreen();
    });
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 8));

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/getStarted');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Background gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF0E5FF),
                  Color(0xFFFBF9FE),
                  Colors.white,
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
          ),

          // Decorative circles
          Positioned(
            top: -100,
            right: -100,
            child: _decorationCircle(
              size: 280,
              opacity: 0.55,
            ),
          ),

          Positioned(
            bottom: -120,
            left: -110,
            child: _decorationCircle(
              size: 320,
              opacity: 0.45,
            ),
          ),

          Positioned(
            top: 180,
            left: -45,
            child: _decorationCircle(
              size: 100,
              opacity: 0.25,
            ),
          ),

          // Animated logo and branding
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Same logo icon as Login and Signup
                  Container(
                    width: 125,
                    height: 125,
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
                          color: primaryPurple.withOpacity(0.22),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: Colors.white,
                      size: 70,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // App name
                  const Text(
                    'Basklet',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: darkPurple,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Tagline
                  const Text(
                    'DISCOVER  •  SHOP  •  SMILE',
                    style: TextStyle(
                      color: Color(0xFF81758F),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.8,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // Decorative line
                  Container(
                    width: 45,
                    height: 4,
                    decoration: BoxDecoration(
                      color: primaryPurple.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Loading indicator
          Positioned(
            bottom: 65,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 27,
                height: 27,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: primaryPurple.withOpacity(0.75),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _decorationCircle({
    required double size,
    required double opacity,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFDCC5F2).withOpacity(opacity),
      ),
    );
  }
}
