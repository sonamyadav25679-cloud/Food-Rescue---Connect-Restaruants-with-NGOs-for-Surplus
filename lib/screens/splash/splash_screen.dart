import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';
import '../../providers/auth_provider.dart';

class WaveClipper extends CustomClipper<Path> {
  final double animationValue;

  WaveClipper(this.animationValue);

  @override
  Path getClip(Size size) {
    final path = Path();
    final waveHeight = 20.0;
    final waveLength = size.width / 2;

    path.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      final y = size.height - waveHeight * sin((x / waveLength) + animationValue);
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(WaveClipper oldClipper) => true;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _scaleController;
  late AnimationController _floatingController;
  late AnimationController _pulseController;
  late AnimationController _colorController;
  late AnimationController _waveController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _floatingAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<Color?> _colorAnimation;
  late Animation<double> _waveAnimation;
  Timer? _timer;
  String _displayedText = '';
  int _currentStep = 0;
  final List<String> _loadingSteps = [
    'Initializing app...',
    'Loading resources...',
    'Connecting services...',
    'Preparing your experience...',
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _floatingController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _colorController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _floatingAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _colorAnimation = ColorTween(
      begin: AppColors.primaryGreen,
      end: AppColors.primaryOrange,
    ).animate(CurvedAnimation(
      parent: _colorController,
      curve: Curves.easeInOut,
    ));

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * 3.14159,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));

    // Start animations with delay
    Future.delayed(const Duration(milliseconds: 200), () {
      _animationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      _scaleController.forward();
    });

    // Start typing animation
    _startTypingAnimation();

    // Start loading steps
    _startLoadingSteps();

    // Navigate after 2 seconds (reduced from 4 for faster loading)
    _timer = Timer(const Duration(seconds: 2), () {
      _navigateToNextScreen();
    });
  }

  void _startTypingAnimation() {
    const fullText = '🌱 Reducing Waste • ❤️ Fighting Hunger';
    int charIndex = 0;

    Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (charIndex < fullText.length && mounted) {
        setState(() {
          _displayedText = fullText.substring(0, charIndex + 1);
        });
        charIndex++;
      } else {
        timer.cancel();
      }
    });
  }

  void _startLoadingSteps() {
    Timer.periodic(const Duration(milliseconds: 750), (timer) {
      if (_currentStep < _loadingSteps.length - 1 && mounted) {
        setState(() {
          _currentStep++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scaleController.dispose();
    _floatingController.dispose();
    _pulseController.dispose();
    _colorController.dispose();
    _waveController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _navigateToNextScreen() {
    // Check if user is already authenticated
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (authProvider.isAuthenticated && userProvider.currentUser != null) {
      // User is already logged in, navigate to their dashboard based on role
      final user = userProvider.currentUser!;
      String routeName = '/home';

      switch (user.role) {
        case UserRole.restaurant:
          routeName = '/restaurant_home';
          break;
        case UserRole.ngo:
          routeName = '/ngo_home';
          break;
        case UserRole.admin:
          routeName = '/admin_dashboard';
          break;
        case UserRole.individual:
          routeName = '/individual_home';
          break;
      }

      Navigator.of(context).pushReplacementNamed(routeName);
    } else {
      // User not authenticated, go to role selection
      Navigator.of(context).pushReplacementNamed('/role_selection');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _colorAnimation.value?.withOpacity(0.8) ?? AppColors.primaryGreen.withOpacity(0.8),
                  AppColors.primaryOrange.withOpacity(0.9),
                  AppColors.primaryGreen.withOpacity(0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Floating particles
                ..._buildFloatingParticles(context),

                // Wave animation at bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _waveAnimation,
                    builder: (context, child) {
                      return ClipPath(
                        clipper: WaveClipper(_waveAnimation.value),
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.1),
                                Colors.white.withOpacity(0.05),
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Center(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Animated Logo/Icon with floating and pulsing effect
                            AnimatedBuilder(
                              animation: Listenable.merge([_floatingAnimation, _pulseAnimation]),
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(0, _floatingAnimation.value),
                                  child: Transform.scale(
                                    scale: _pulseAnimation.value,
                                    child: child,
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 40,
                                      offset: const Offset(0, 20),
                                    ),
                                    BoxShadow(
                                      color: (_colorAnimation.value ?? AppColors.primaryGreen).withOpacity(0.4),
                                      blurRadius: 30,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.restaurant_menu,
                                  size: 80,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: (_colorAnimation.value ?? AppColors.primaryGreen).withOpacity(0.5),
                                      blurRadius: 20,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            // App Name with gradient text
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: [
                                  Colors.white,
                                  _colorAnimation.value ?? AppColors.primaryGreen,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ).createShader(bounds),
                              child: const Text(
'ResQNet: A Smart Donation & Resource Sharing System',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 3,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      offset: Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // New subtitle
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
'Connect • Share • Impact',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Typing Tagline Animation
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _displayedText,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                            const SizedBox(height: 40),

                            // Attractive visual elements instead of circle
                            Container(
                              width: 200,
                              height: 120,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Animated restaurant icon
                                  AnimatedBuilder(
                                    animation: _pulseAnimation,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: _pulseAnimation.value,
                                        child: Container(
                                          padding: const EdgeInsets.all(20),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(0.3),
                                              width: 2,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.restaurant_menu,
                                            size: 40,
                                            color: Colors.white,
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  // Animated NGO icon
                                  Positioned(
                                    right: 10,
                                    bottom: 10,
                                    child: AnimatedBuilder(
                                      animation: _floatingAnimation,
                                      builder: (context, child) {
                                        return Transform.translate(
                                          offset: Offset(0, _floatingAnimation.value * 0.5),
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(15),
                                              border: Border.all(
                                                color: Colors.white.withOpacity(0.4),
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.volunteer_activism,
                                              size: 24,
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  // Animated heart icon
                                  Positioned(
                                    left: 10,
                                    top: 10,
                                    child: AnimatedBuilder(
                                      animation: _colorController,
                                      builder: (context, child) {
                                        return Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: (_colorAnimation.value ?? AppColors.primaryGreen).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(0.3),
                                              width: 1,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.favorite,
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Dynamic Loading Text with steps
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    _loadingSteps[_currentStep],
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            // Enhanced Progress Indicator with steps
                            Container(
                              width: 120,
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: (_currentStep + 1) / _loadingSteps.length,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _colorAnimation.value ?? Colors.white,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 15),

                            // Version info with animated dots
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'v1.0.0',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.6),
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    return Opacity(
                                      opacity: _pulseController.value,
                                      child: Text(
                                        '●',
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: _colorAnimation.value ?? AppColors.primaryGreen,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildFloatingParticles(BuildContext context) {
    final particles = <Widget>[];
    final random = Random(42); // Fixed seed for consistent animation
    final size = MediaQuery.of(context).size;

    for (int i = 0; i < 15; i++) {
      particles.add(
        Positioned(
          left: random.nextDouble() * size.width,
          top: random.nextDouble() * size.height,
          child: AnimatedBuilder(
            animation: _floatingController,
            builder: (context, child) {
              return Opacity(
                opacity: 0.1 + (sin((_floatingController.value * 2 * pi) + (i * 0.5)) * 0.05),
                child: Container(
                  width: 4 + random.nextDouble() * 8,
                  height: 4 + random.nextDouble() * 8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.3),
                        blurRadius: 2,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return particles;
  }
}
