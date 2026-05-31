import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:greenguard/services/auth_service.dart';
import 'package:greenguard/screens/home_screen.dart';
import 'package:greenguard/screens/onboarding_screen1.dart';
import 'package:greenguard/screens/login_screen.dart';
import 'user_preference_screen.dart';
import '../screens/profile_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;
  int _currentStep = 1;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_controller);

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(_controller);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _currentStep = 2;
        });
        _controller.forward();

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _navigateToNextScreen();
          }
        });
      }
    });
  }

  Future<bool> _checkOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('seen_onboarding') ?? false;
    } catch (e) {
      print("Error checking onboarding status: $e");
      return false;
    }
  }

  // Updated navigation method
  Future<void> _navigateToNextScreen() async {
    if (!mounted) return;

    final user = _authService.getCurrentUser();
    bool isLoggedIn = user != null;

    if (isLoggedIn) {
      final prefs = await SharedPreferences.getInstance();
      final hasSetPreference = prefs.getBool('hasSetPreference') ?? false;

      if (hasSetPreference) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const UserPreferenceScreen()),
          );
        }
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('seen_onboarding');

      bool seenOnboarding = await _checkOnboardingStatus();
      if (seenOnboarding) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      } else {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const OnboardingScreen1()),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _currentStep == 1
            ? _buildSplashImage()
            : _buildLoadingScreen(),
      ),
    );
  }

  Widget _buildSplashImage() {
    return Container(
      key: const ValueKey('splash_image'),
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF0C5F2C), // Green background
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'GreenGuard',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'AI-Based Plant Health Monitoring & Care System',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                  letterSpacing: 0.1,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white,
                  decorationThickness: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          key: const ValueKey('loading_screen'),
          width: double.infinity,
          height: double.infinity,
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF0C5F2C),
                        child: const Center(
                          child: Icon(
                            Icons.eco_rounded,
                            size: 100,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'GreenGuard',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0C5F2C),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                width: 120,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF0C5F2C),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Preparing your experience...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}