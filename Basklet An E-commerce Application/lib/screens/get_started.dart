
import 'dart:async';
import 'package:flutter/material.dart';

class getStarted extends StatefulWidget {
  const getStarted({super.key});

  @override
  State<getStarted> createState() => _getStartedState();
}

class _onBoardingData {
  final IconData icon;
  final IconData floatingIconOne;
  final IconData floatingIconTwo;
  final String title;
  final String subTitle;
  final Color accent;

  const _onBoardingData({
    required this.icon,
    required this.floatingIconOne,
    required this.floatingIconTwo,
    required this.title,
    required this.subTitle,
    required this.accent,
  });
}

class _getStartedState extends State<getStarted>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  Timer? _autoSlideTimer;

  static const Color _primary = Color(0xFF7C3DB5);
  static const Color _darkPurple = Color(0xFF54218B);
  static const Color _background = Color(0xFFFBF9FE);
  static const Color _lavender = Color(0xFFF0E5FF);

  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  late Animation<double> _rotationAnimation;

  final List<_onBoardingData> _pages = [
    const _onBoardingData(
      icon: Icons.shopping_bag_rounded,
      floatingIconOne: Icons.favorite_rounded,
      floatingIconTwo: Icons.shopping_cart_rounded,
      title: 'Smarter Shopping\nBrighter Choices',
      subTitle:
      'Discover products picked just for you, from sellers you can trust.',
      accent: Color(0xFF9B65CE),
    ),
    const _onBoardingData(
      icon: Icons.local_shipping_rounded,
      floatingIconOne: Icons.inventory_2_rounded,
      floatingIconTwo: Icons.location_on_rounded,
      title: 'Delivered Right\nTo Your Door',
      subTitle:
      'Order with confidence and follow your package every step of the way.',
      accent: Color(0xFF8B55C2),
    ),
    const _onBoardingData(
      icon: Icons.sell_rounded,
      floatingIconOne: Icons.percent_rounded,
      floatingIconTwo: Icons.notifications_active_rounded,
      title: 'Deals Worth\nWaiting For',
      subTitle:
      'Watch price history and get alerts when the products you love drop in price.',
      accent: Color(0xFFAA72D6),
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  @override
  void initState() {
    super.initState();

    // Floating animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(
      begin: -12,
      end: 12,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _rotationAnimation = Tween<double>(
      begin: -0.10,
      end: 0.10,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    // Automatically change page every 4 seconds
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();

    _autoSlideTimer = Timer.periodic(
      const Duration(seconds: 4),
          (timer) {
        if (!mounted || !_pageController.hasClients) return;

        if (_isLastPage) {
          _pageController.animateToPage(
            0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        } else {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        }
      },
    );
  }

  void _goToAccountType() {
    _autoSlideTimer?.cancel();

    Navigator.pushReplacementNamed(context, '/account-type');
  }

  void _onNext() {
    if (_isLastPage) {
      _goToAccountType();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0E5FF),
              Color(0xFFFBF9FE),
              Colors.white,
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top branding
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.shopping_bag_rounded,
                      color: _primary,
                      size: 23,
                    ),
                    SizedBox(width: 8),
                    Text('Basklet', style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: _darkPurple,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),

              // Onboarding pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _buildPage(_pages[index], index);
                  },
                ),
              ),

              // Page indicators
              _buildDots(),

              const SizedBox(height: 25),

              // Next / Get Started button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: _primary.withOpacity(0.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLastPage ? 'Get Started' : 'Next',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Skip button
              TextButton(
                onPressed: _goToAccountType,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(_onBoardingData data, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 5),

          // Bigger animated illustration
          Expanded(
            flex: 7,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: animation,
                      child: child,
                    ),
                  );
                },
                child: _buildAnimatedIllustration(
                  data,
                  key: ValueKey(index),
                ),
              ),
            ),
          ),

          const SizedBox(height: 5),

          // Page title
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: _darkPurple,
            ),
          ),

          const SizedBox(height: 10),

          // Description
          Text(
            data.subTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF81758F),
            ),
          ),

          const SizedBox(height: 18),
        ],
      ),
    );
  }

  // Large animated shopping / delivery / deals illustration
  Widget _buildAnimatedIllustration(
      _onBoardingData data, {
        required Key key,
      }) {
    return SizedBox(
      key: key,
      width: double.infinity,
      height: double.infinity,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 350,
          height: 350,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Large outer circle
              Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _lavender,
                  border: Border.all(
                    color: const Color(0xFFDCC5F2),
                    width: 2,
                  ),
                ),
              ),

              // Inner circle
              Container(
                width: 235,
                height: 235,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      data.accent.withOpacity(0.16),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              // Main floating icon
              AnimatedBuilder(
                animation: _floatAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnimation.value),
                    child: child,
                  );
                },
                child: Container(
                  width: 165,
                  height: 165,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        data.accent,
                        _primary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(43),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withOpacity(0.28),
                        blurRadius: 35,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    color: Colors.white,
                    size: 92,
                  ),
                ),
              ),

              // Floating badge - top right
              Positioned(
                top: 28,
                right: 28,
                child: AnimatedBuilder(
                  animation: _rotationAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -_floatAnimation.value),
                      child: Transform.rotate(
                        angle: _rotationAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: _floatingBadge(
                    data.floatingIconOne,
                    const Color(0xFFE9D9FF),
                    _primary,
                  ),
                ),
              ),

              // Floating badge - bottom left
              Positioned(
                bottom: 32,
                left: 25,
                child: AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatAnimation.value * 0.7),
                      child: child,
                    );
                  },
                  child: _floatingBadge(
                    data.floatingIconTwo,
                    Colors.white,
                    data.accent,
                  ),
                ),
              ),

              // Sparkles
              Positioned(
                top: 65,
                left: 43,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: data.accent,
                  size: 32,
                ),
              ),

              Positioned(
                bottom: 72,
                right: 38,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: data.accent.withOpacity(0.7),
                  size: 25,
                ),
              ),

              Positioned(
                top: 115,
                right: 65,
                child: Icon(
                  Icons.circle,
                  color: data.accent.withOpacity(0.35),
                  size: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _floatingBadge(
      IconData icon,
      Color background,
      Color foreground,
      ) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: _darkPurple.withOpacity(0.13),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: foreground,
        size: 34,
      ),
    );
  }

  // Page indicators
  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final bool active = index == _currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 25 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? _primary : const Color(0xFFDCC5F2),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }
}
