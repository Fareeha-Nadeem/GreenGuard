import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import 'home_screen.dart';
import 'signup_screen.dart';
import '../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../providers/locale_provider.dart';
import 'user_preference_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  final FirebaseService _firebaseService = FirebaseService();

  bool _emailHasError = false;
  bool _passwordHasError = false;
  String? _emailErrorText;
  String? _passwordErrorText;

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'welcome_back': return 'Welcome Back!';
        case 'sign_in_continue': return 'Sign in to continue your plant care journey';
        case 'email_address': return 'Email Address';
        case 'password': return 'Password';
        case 'remember_me': return 'Remember me';
        case 'forgot_password': return 'Forgot Password?';
        case 'sign_in': return 'Sign In';
        case 'or_continue_with': return 'or continue with';
        case 'continue_with_google': return 'Continue with Google';
        case 'dont_have_account': return "Don't have an account? ";
        case 'sign_up': return 'Sign Up';
        case 'email_required': return 'Email is required';
        case 'invalid_email': return 'Invalid email format';
        case 'password_required': return 'Password is required';
        case 'password_min_length': return 'Password must be at least 6 characters';
        case 'login_successful': return '✓ Login Successful!';
        case 'google_login_successful': return '✓ Google Login Successful!';
        default: return key;
      }
    } else {
      switch (key) {
        case 'welcome_back': return 'خوش آمدید!';
        case 'sign_in_continue': return 'اپنے پودوں کی دیکھ بھال کا سفر جاری رکھیں';
        case 'email_address': return 'ای میل ایڈریس';
        case 'password': return 'پاس ورڈ';
        case 'remember_me': return 'مجھے یاد رکھیں';
        case 'forgot_password': return 'پاس ورڈ بھول گئے؟';
        case 'sign_in': return 'سائن ان کریں';
        case 'or_continue_with': return 'یا اس کے ساتھ جاری رکھیں';
        case 'continue_with_google': return 'گوگل کے ساتھ جاری رکھیں';
        case 'dont_have_account': return 'اکاؤنٹ نہیں ہے؟ ';
        case 'sign_up': return 'سائن اپ کریں';
        case 'email_required': return 'ای میل درکار ہے';
        case 'invalid_email': return 'غلط ای میل فارمیٹ';
        case 'password_required': return 'پاس ورڈ درکار ہے';
        case 'password_min_length': return 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے';
        case 'login_successful': return '✓ سائن ان کامیاب!';
        case 'google_login_successful': return '✓ گوگل سائن ان کامیاب!';
        default: return key;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    final bool? rememberMe = prefs.getBool('remember_me');

    if (rememberMe == true) {
      setState(() {
        _rememberMe = true;
        _emailController.text = prefs.getString('saved_email') ?? '';
        _passwordController.text = prefs.getString('saved_password') ?? '';
      });
    }
  }

  Future<void> _saveRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('saved_email', _emailController.text.trim());
      await prefs.setString('saved_password', _passwordController.text);
      await prefs.setBool('remember_me', true);
    } else {
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
      await prefs.setBool('remember_me', false);
    }
  }
// ===========================
//  _navigateAfterLogin()
// ===========================

  Future<void> _navigateAfterLogin(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.reload();

    final hasCompletedPreferences =
        prefs.getBool('hasCompletedPreferences') ?? false;

    await prefs.setBool('is_logged_in', true);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
        hasCompletedPreferences
            ? const HomeScreen()
            : const UserPreferenceScreen(),
      ),
          (route) => false,
    );
  }

// GOOGLE SIGN-IN
  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );


      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      if (userCredential.user == null) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('Error', 'Failed to sign in with Google');
        return;
      }

      // Save to Firestore
      await _firebaseService.saveGoogleUserToFirestore(
        userCredential.user,
        googleUser,
      );

      if (!mounted) return;

      // Load profile data
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      await profileProvider.forceReload();

      // Get language preference
      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final isUrdu = localeProvider.locale.languageCode == 'ur';

      final prefs = await SharedPreferences.getInstance();
      final hasCompletedPreferences = prefs.getBool('hasCompletedPreferences') ?? false;



      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _translate('google_login_successful', isUrdu), // ✅ FIXED: positional argument, not named
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            duration: const Duration(milliseconds: 800),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }

      await _navigateAfterLogin(context);

    } catch (e) {
      print("Google Sign-In ERROR: $e");
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Google Sign-In Failed', e.toString());
    }
  }

  // EMAIL SIGN IN
  Future<void> _login() async {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    setState(() {
      _emailHasError = false;
      _passwordHasError = false;
      _emailErrorText = null;
      _passwordErrorText = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _firebaseService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;


      if (result['success'] == true) {
        await _saveRememberMe();

        final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);

        await profileProvider.forceReload();

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _translate('login_successful', isUrdu),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            duration: const Duration(milliseconds: 800),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );

        await Future.delayed(const Duration(milliseconds: 100));

        await _navigateAfterLogin(context);
      } else {
        setState(() {
          _isLoading = false;
        });

        String errorCode = result['errorCode'] ?? '';
        if (errorCode == 'user-not-found') {
          setState(() {
            _emailHasError = true;
            _emailErrorText = 'No account found with this email';
          });
        } else if (errorCode == 'wrong-password') {
          setState(() {
            _passwordHasError = true;
            _passwordErrorText = 'Incorrect password';
          });
        }

        _showErrorSnackBar('Login Failed', result['message']);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        _showErrorSnackBar('Login Error', 'An error occurred. Please try again.');
      }
    }
  }

  void _showErrorSnackBar(String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 4),
            Text(message, style: GoogleFonts.poppins(fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF4CAF50),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF0C5F2C),
                ),
              ),
            ),

            if (_isLoading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF0C5F2C),
                    strokeWidth: 3,
                  ),
                ),
              ),

            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: screenHeight - MediaQuery.of(context).padding.top - 140,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: isSmallScreen ? 20 : 40),
                          Column(
                            children: [
                              Container(
                                width: isSmallScreen ? 80 : 100,
                                height: isSmallScreen ? 80 : 100,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.green.withOpacity(0.2),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.eco_rounded,
                                  size: isSmallScreen ? 50 : 60,
                                  color: const Color(0xFF0C5F2C),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                _translate('welcome_back', isUrdu),
                                style: GoogleFonts.poppins(
                                  fontSize: isSmallScreen ? 26 : 32,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0C5F2C),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  _translate('sign_in_continue', isUrdu),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: isSmallScreen ? 14 : 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isSmallScreen ? 30 : 50),
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: screenWidth > 600 ? 40 : 20),
                            padding: EdgeInsets.all(isSmallScreen ? 20 : 28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 25,
                                  spreadRadius: 5,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                              border: Border.all(color: const Color(0xFFE8F5E9), width: 1.5),
                            ),
                            child: _buildLoginForm(isSmallScreen, isUrdu, screenWidth),
                          ),
                          SizedBox(height: isSmallScreen ? 30 : 50),
                        ],
                      ),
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

  Widget _buildLoginForm(bool isSmallScreen, bool isUrdu, double screenWidth) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _emailController,
            style: GoogleFonts.poppins(fontSize: isSmallScreen ? 14 : 16),
            decoration: InputDecoration(
              labelText: _translate('email_address', isUrdu),
              labelStyle: GoogleFonts.poppins(
                fontSize: isSmallScreen ? 13 : 14,
                color: _emailHasError ? Colors.red : Colors.grey[600],
              ),
              prefixIcon: Icon(
                Icons.email_rounded,
                color: _emailHasError ? Colors.red : const Color(0xFF0C5F2C),
              ),
              errorText: _emailErrorText,
              errorStyle: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: _emailHasError ? Colors.red : Colors.grey[300]!,
                  width: _emailHasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: _emailHasError ? Colors.red : const Color(0xFF0C5F2C),
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: _emailHasError ? Colors.red.withOpacity(0.08) : const Color(0xFFF9FFF9),
              contentPadding: EdgeInsets.symmetric(
                vertical: isSmallScreen ? 14 : 16,
                horizontal: 16,
              ),
            ),
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) {
              if (_emailHasError) {
                setState(() {
                  _emailHasError = false;
                  _emailErrorText = null;
                });
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return _translate('email_required', isUrdu);
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return _translate('invalid_email', isUrdu);
              }
              return null;
            },
          ),
          SizedBox(height: isSmallScreen ? 18 : 24),
          TextFormField(
            controller: _passwordController,
            style: GoogleFonts.poppins(fontSize: isSmallScreen ? 14 : 16),
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: _translate('password', isUrdu),
              labelStyle: GoogleFonts.poppins(
                fontSize: isSmallScreen ? 13 : 14,
                color: _passwordHasError ? Colors.red : Colors.grey[600],
              ),
              prefixIcon: Icon(
                Icons.lock_rounded,
                color: _passwordHasError ? Colors.red : const Color(0xFF0C5F2C),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: _passwordHasError ? Colors.red : const Color(0xFF0C5F2C),
                  size: isSmallScreen ? 20 : 24,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
              errorText: _passwordErrorText,
              errorStyle: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: _passwordHasError ? Colors.red : Colors.grey[300]!,
                  width: _passwordHasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: _passwordHasError ? Colors.red : const Color(0xFF0C5F2C),
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: _passwordHasError ? Colors.red.withOpacity(0.08) : const Color(0xFFF9FFF9),
              contentPadding: EdgeInsets.symmetric(
                vertical: isSmallScreen ? 14 : 16,
                horizontal: 16,
              ),
            ),
            onChanged: (value) {
              if (_passwordHasError) {
                setState(() {
                  _passwordHasError = false;
                  _passwordErrorText = null;
                });
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return _translate('password_required', isUrdu);
              }
              if (value.length < 6) {
                return _translate('password_min_length', isUrdu);
              }
              return null;
            },
          ),
          SizedBox(height: isSmallScreen ? 14 : 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                      activeColor: const Color(0xFF0C5F2C),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _rememberMe = !_rememberMe;
                      });
                    },
                    child: Text(
                      _translate('remember_me', isUrdu),
                      style: GoogleFonts.poppins(
                        fontSize: isSmallScreen ? 12 : 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 24 : 32),
          SizedBox(
            width: double.infinity,
            height: isSmallScreen ? 50 : 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C5F2C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: _isLoading
                  ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.9)),
                ),
              )
                  : Text(
                _translate('sign_in', isUrdu),
                style: GoogleFonts.poppins(
                  fontSize: isSmallScreen ? 15 : 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(height: isSmallScreen ? 24 : 32),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  _translate('or_continue_with', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 12 : 13,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
            ],
          ),
          SizedBox(height: isSmallScreen ? 24 : 32),
          SizedBox(
            width: double.infinity,
            height: isSmallScreen ? 50 : 56,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _signInWithGoogle,
              icon: FaIcon(
                FontAwesomeIcons.google,
                color: const Color(0xFFDB4437),
                size: isSmallScreen ? 18 : 20,
              ),
              label: Text(
                _translate('continue_with_google', isUrdu),
                style: GoogleFonts.poppins(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey[300]!, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: Colors.white,
              ),
            ),
          ),
          SizedBox(height: isSmallScreen ? 28 : 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _translate('dont_have_account', isUrdu),
                style: GoogleFonts.poppins(
                  fontSize: isSmallScreen ? 13 : 15,
                  color: Colors.grey[700],
                ),
              ),
              GestureDetector(
                onTap: () {
                  _emailController.clear();
                  _passwordController.clear();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignupScreen()),
                  );
                },
                child: Text(
                  _translate('sign_up', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 13 : 15,
                    color: const Color(0xFF0C5F2C),
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}