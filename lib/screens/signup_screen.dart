import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import 'login_screen.dart';
import '../services/firebase_service.dart';
import '../providers/locale_provider.dart';
import 'user_preference_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignupScreen extends StatefulWidget {
  final String? prefilledEmail;
  const SignupScreen({super.key, this.prefilledEmail});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
  TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  bool _fullNameHasError = false;
  bool _emailHasError = false;
  bool _passwordHasError = false;
  bool _confirmPasswordHasError = false;

  String? _fullNameErrorText;
  String? _emailErrorText;
  String? _passwordErrorText;
  String? _confirmPasswordErrorText;

  bool _hasMinLength = false;
  bool _hasUpperCase = false;
  bool _hasLowerCase = false;
  bool _hasNumber = false;
  bool _hasSpecialChar = false;

  final FirebaseService _firebaseService = FirebaseService();

  String t(String key) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      switch (key) {
        case 'createAccount': return 'Create Account';
        case 'joinCommunity': return 'Join our plant care community';
        case 'fullName': return 'Full Name';
        case 'enterFullName': return 'e.g., John Doe';
        case 'fullNameRequired': return 'Full name is required';
        case 'onlyAlphabets': return 'Only alphabets allowed';
        case 'nameMinLength': return 'Name must be at least 3 characters';
        case 'emailAddress': return 'Email Address';
        case 'enterEmail': return 'name@gmail.com';
        case 'emailRequired': return 'Email is required';
        case 'onlyGmail': return 'Only Gmail addresses allowed';
        case 'password': return 'Password';
        case 'createStrongPassword': return 'Create a strong password';
        case 'passwordRequired': return 'Password is required';
        case 'passwordMinLength': return 'Password must be at least 8 characters';
        case 'useStrongPassword': return 'Password too weak. Meet at least 4 conditions';
        case 'confirmPassword': return 'Confirm Password';
        case 'reEnterPassword': return 'Re-enter your password';
        case 'pleaseConfirmPassword': return 'Please confirm your password';
        case 'passwordsDoNotMatch': return 'Passwords do not match';
        case 'passwordStrength': return 'Password Strength';
        case 'weak': return 'Weak';
        case 'fair': return 'Fair';
        case 'good': return 'Good';
        case 'strong': return 'Strong';
        case 'chars': return 'chars';
        case 'iAgreeToThe': return 'I agree to the ';
        case 'termsOfService': return 'Terms of Service';
        case 'and': return ' and ';
        case 'privacyPolicy': return 'Privacy Policy';
        case 'createAccountBtn': return 'Create Account';
        case 'alreadyHaveAccount': return 'Already have an account? ';
        case 'signIn': return 'Sign In';
        case 'pleaseAgreeToTerms': return 'Please agree to Terms & Privacy Policy';
        case 'accountCreated': return '✓ Account Created!';
        case 'emailAlreadyUsed': return 'Email Already Registered!';
        case 'tryAnother': return 'Try Another Email';
        case 'signInBtn': return 'Sign In';
        default: return key;
      }
    } else {
      switch (key) {
        case 'createAccount': return 'اکاؤنٹ بنائیں';
        case 'joinCommunity': return 'ہمارے پودوں کی کمیونٹی میں شامل ہوں';
        case 'fullName': return 'پورا نام';
        case 'enterFullName': return 'مثال: احمد علی';
        case 'fullNameRequired': return 'پورا نام درکار ہے';
        case 'onlyAlphabets': return 'صرف حروف تہجی کی اجازت ہے';
        case 'nameMinLength': return 'نام کم از کم 3 حروف کا ہونا چاہیے';
        case 'emailAddress': return 'ای میل ایڈریس';
        case 'enterEmail': return 'name@gmail.com';
        case 'emailRequired': return 'ای میل درکار ہے';
        case 'onlyGmail': return 'صرف جی میل کی اجازت ہے';
        case 'password': return 'پاس ورڈ';
        case 'createStrongPassword': return 'مضبوط پاس ورڈ بنائیں';
        case 'passwordRequired': return 'پاس ورڈ درکار ہے';
        case 'passwordMinLength': return 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے';
        case 'useStrongPassword': return 'کمزور پاس ورڈ۔ کم از کم 4 شرائط پوری کریں';
        case 'confirmPassword': return 'پاس ورڈ کی تصدیق';
        case 'reEnterPassword': return 'پاس ورڈ دوبارہ درج کریں';
        case 'pleaseConfirmPassword': return 'براہ کرم پاس ورڈ کی تصدیق کریں';
        case 'passwordsDoNotMatch': return 'پاس ورڈ ملتے نہیں ہیں';
        case 'passwordStrength': return 'پاس ورڈ کی مضبوطی';
        case 'weak': return 'کمزور';
        case 'fair': return 'مناسب';
        case 'good': return 'اچھا';
        case 'strong': return 'مضبوط';
        case 'chars': return 'حروف';
        case 'iAgreeToThe': return 'میں ';
        case 'termsOfService': return 'شرائط سے اتفاق کرتا ہوں';
        case 'and': return ' اور ';
        case 'privacyPolicy': return 'رازداری کی پالیسی';
        case 'createAccountBtn': return 'اکاؤنٹ بنائیں';
        case 'alreadyHaveAccount': return 'پہلے سے اکاؤنٹ ہے؟ ';
        case 'signIn': return 'سائن ان کریں';
        case 'pleaseAgreeToTerms': return 'براہ کرم شرائط سے اتفاق کریں';
        case 'accountCreated': return '✓ اکاؤنٹ بن گیا!';
        case 'emailAlreadyUsed': return 'یہ ای میل پہلے سے رجسٹرڈ ہے!';
        case 'tryAnother': return 'دوسری ای میل استعمال کریں';
        case 'signInBtn': return 'سائن ان کریں';
        default: return key;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.prefilledEmail != null) {
      _emailController.text = widget.prefilledEmail!;
    }
    _passwordController.addListener(_checkPasswordStrength);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_checkPasswordStrength);
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _checkPasswordStrength() {
    String password = _passwordController.text;
    setState(() {
      _hasMinLength = password.length >= 8;
      _hasUpperCase = password.contains(RegExp(r'[A-Z]'));
      _hasLowerCase = password.contains(RegExp(r'[a-z]'));
      _hasNumber = password.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  bool _isStrongPassword() {
    int strengthCount = 0;
    if (_hasMinLength) strengthCount++;
    if (_hasUpperCase) strengthCount++;
    if (_hasLowerCase) strengthCount++;
    if (_hasNumber) strengthCount++;
    if (_hasSpecialChar) strengthCount++;
    return strengthCount >= 4;
  }

  String _getPasswordStrength() {
    if (_passwordController.text.isEmpty) return '';
    int metCriteria = [_hasMinLength, _hasUpperCase, _hasLowerCase, _hasNumber, _hasSpecialChar]
        .where((value) => value)
        .length;

    if (metCriteria <= 2) return t('weak');
    if (metCriteria == 3) return t('fair');
    if (metCriteria == 4) return t('good');
    return t('strong');
  }

  Color _getStrengthColor() {
    if (_passwordController.text.isEmpty) return Colors.grey;
    int metCriteria = [_hasMinLength, _hasUpperCase, _hasLowerCase, _hasNumber, _hasSpecialChar]
        .where((value) => value)
        .length;

    if (metCriteria <= 2) return Colors.red;
    if (metCriteria == 3) return Colors.orange;
    if (metCriteria == 4) return Colors.lightGreen;
    return Colors.green;
  }

  double _getStrengthValue() {
    if (_passwordController.text.isEmpty) return 0.0;
    int metCriteria = [_hasMinLength, _hasUpperCase, _hasLowerCase, _hasNumber, _hasSpecialChar]
        .where((value) => value)
        .length;
    return metCriteria / 5.0;
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeToTerms) {
      _showErrorSnackBar(
        'Terms Required',
        t('pleaseAgreeToTerms'),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _confirmPasswordHasError = true;
        _confirmPasswordErrorText = t('passwordsDoNotMatch');
      });
      _showErrorSnackBar('Error', t('passwordsDoNotMatch'));
      return;
    }

    if (!_isStrongPassword()) {
      setState(() {
        _passwordHasError = true;
        _passwordErrorText = t('useStrongPassword');
      });
      _showErrorSnackBar('Weak Password', t('useStrongPassword'));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _firebaseService.signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
      );

      if (!mounted) return;


      if (result['success'] == true) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setBool('is_logged_in', true);
        await prefs.setBool('hasCompletedPreferences', false);

        final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);

        await profileProvider.forceReload();

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        _showSuccessSnackBar(t('accountCreated'));

        await Future.delayed(const Duration(milliseconds: 100));

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const UserPreferenceScreen(),
          ),
              (route) => false,
        );
      } else {
        setState(() {
          _isLoading = false;
        });

        String errorCode = result['errorCode'] ?? '';
        if (errorCode == 'email-already-in-use') {
          setState(() {
            _emailHasError = true;
            _emailErrorText = 'Email already registered';
          });
          _showEmailAlreadyUsedDialog();
        } else {
          _showErrorSnackBar('Signup Failed', result['message']);
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        _showErrorSnackBar('Signup Error', 'An error occurred. Please try again.');
      }
    }
  }

  void _showEmailAlreadyUsedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.red.shade400,
                    Colors.orange.shade400,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_read_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t('emailAlreadyUsed'),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0C5F2C),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          'This email is already registered. Please sign in with your existing account or use a different email.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[700],
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _emailController.clear();
                        _emailHasError = false;
                        _emailErrorText = null;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(
                          color: Color(0xFF0C5F2C), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      t('tryAnother'),
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF0C5F2C),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0C5F2C),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      t('signInBtn'),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildCriteriaChip(String label, bool isMet) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isMet ? Colors.green.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMet ? Colors.green.shade300 : Colors.grey.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14,
            color: isMet ? Colors.green : Colors.grey[600],
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isMet ? Colors.green.shade700 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -30,
              left: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0C5F2C).withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4CAF50).withOpacity(0.08),
                ),
              ),
            ),

            // Loading overlay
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C5F2C).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF0C5F2C),
                            size: 18,
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Column(
                        children: [
                          Column(
                            children: [
                              Container(
                                width: isSmallScreen ? 90 : 110,
                                height: isSmallScreen ? 90 : 110,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0C5F2C).withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.person_add_alt_1_rounded,
                                  size: isSmallScreen ? 45 : 60,
                                  color: const Color(0xFF0C5F2C),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                t('createAccount'),
                                style: GoogleFonts.poppins(
                                  fontSize: isSmallScreen ? 26 : 32,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0C5F2C),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                t('joinCommunity'),
                                style: GoogleFonts.poppins(
                                  fontSize: isSmallScreen ? 14 : 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          Container(
                            padding: EdgeInsets.all(isSmallScreen ? 20 : 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                  offset: const Offset(0, 15),
                                ),
                              ],
                              border: Border.all(
                                color: const Color(0xFFE8F5E9),
                                width: 1.5,
                              ),
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Full name
                                  TextFormField(
                                    controller: _fullNameController,
                                    style: GoogleFonts.poppins(
                                      fontSize: isSmallScreen ? 14 : 16,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: t('fullName'),
                                      labelStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: _fullNameHasError
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                      hintText: t('enterFullName'),
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: Colors.grey[400],
                                      ),
                                      prefixIcon: Icon(
                                        Icons.person_outline_rounded,
                                        color: _fullNameHasError
                                            ? Colors.red
                                            : const Color(0xFF0C5F2C),
                                      ),
                                      errorText: _fullNameErrorText,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _fullNameHasError
                                              ? Colors.red
                                              : Colors.grey[300]!,
                                          width:
                                          _fullNameHasError ? 2 : 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _fullNameHasError
                                              ? Colors.red
                                              : const Color(0xFF0C5F2C),
                                          width: 2,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: _fullNameHasError
                                          ? Colors.red.withOpacity(0.08)
                                          : const Color(0xFFF9FFF9),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: isSmallScreen ? 14 : 16,
                                        horizontal: 16,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (_fullNameHasError) {
                                        setState(() {
                                          _fullNameHasError = false;
                                          _fullNameErrorText = null;
                                        });
                                      }
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        setState(() {
                                          _fullNameHasError = true;
                                          _fullNameErrorText =
                                              t('fullNameRequired');
                                        });
                                        return '';
                                      }
                                      if (!RegExp(r'^[a-zA-Z\s]+$')
                                          .hasMatch(value)) {
                                        setState(() {
                                          _fullNameHasError = true;
                                          _fullNameErrorText =
                                              t('onlyAlphabets');
                                        });
                                        return '';
                                      }
                                      if (value.length < 3) {
                                        setState(() {
                                          _fullNameHasError = true;
                                          _fullNameErrorText =
                                              t('nameMinLength');
                                        });
                                        return '';
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 20),

                                  // Email
                                  TextFormField(
                                    controller: _emailController,
                                    style: GoogleFonts.poppins(
                                      fontSize: isSmallScreen ? 14 : 16,
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      labelText: t('emailAddress'),
                                      labelStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: _emailHasError
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                      hintText: t('enterEmail'),
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: Colors.grey[400],
                                      ),
                                      prefixIcon: Icon(
                                        Icons.email_rounded,
                                        color: _emailHasError
                                            ? Colors.red
                                            : const Color(0xFF0C5F2C),
                                      ),
                                      errorText: _emailErrorText,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _emailHasError
                                              ? Colors.red
                                              : Colors.grey[300]!,
                                          width: _emailHasError ? 2 : 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _emailHasError
                                              ? Colors.red
                                              : const Color(0xFF0C5F2C),
                                          width: 2,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: _emailHasError
                                          ? Colors.red.withOpacity(0.08)
                                          : const Color(0xFFF9FFF9),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: isSmallScreen ? 14 : 16,
                                        horizontal: 16,
                                      ),
                                    ),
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
                                        setState(() {
                                          _emailHasError = true;
                                          _emailErrorText = t('emailRequired');
                                        });
                                        return '';
                                      }
                                      if (!RegExp(
                                          r'^[a-zA-Z0-9._%+-]+@gmail\.com$')
                                          .hasMatch(value)) {
                                        setState(() {
                                          _emailHasError = true;
                                          _emailErrorText = t('onlyGmail');
                                        });
                                        return '';
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 20),

                                  // Password
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    style: GoogleFonts.poppins(
                                      fontSize: isSmallScreen ? 14 : 16,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: t('password'),
                                      labelStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: _passwordHasError
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                      hintText: t('createStrongPassword'),
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: Colors.grey[400],
                                      ),
                                      prefixIcon: Icon(
                                        Icons.lock_outline_rounded,
                                        color: _passwordHasError
                                            ? Colors.red
                                            : const Color(0xFF0C5F2C),
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: _passwordHasError
                                              ? Colors.red
                                              : const Color(0xFF0C5F2C),
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword =
                                            !_obscurePassword;
                                          });
                                        },
                                      ),
                                      errorText: _passwordErrorText,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _passwordHasError
                                              ? Colors.red
                                              : Colors.grey[300]!,
                                          width: _passwordHasError ? 2 : 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _passwordHasError
                                              ? Colors.red
                                              : const Color(0xFF0C5F2C),
                                          width: 2,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: _passwordHasError
                                          ? Colors.red.withOpacity(0.08)
                                          : const Color(0xFFF9FFF9),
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
                                        setState(() {
                                          _passwordHasError = true;
                                          _passwordErrorText =
                                              t('passwordRequired');
                                        });
                                        return '';
                                      }
                                      if (value.length < 8) {
                                        setState(() {
                                          _passwordHasError = true;
                                          _passwordErrorText =
                                              t('passwordMinLength');
                                        });
                                        return '';
                                      }
                                      if (!_isStrongPassword()) {
                                        setState(() {
                                          _passwordHasError = true;
                                          _passwordErrorText =
                                              t('useStrongPassword');
                                        });
                                        return '';
                                      }
                                      return null;
                                    },
                                  ),

                                  // Password strength meter
                                  if (_passwordController.text.isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5FFF5),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                            color: Colors.grey.shade300),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                t('passwordStrength'),
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: _getStrengthColor()
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                  BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  _getPasswordStrength(),
                                                  style:
                                                  GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    fontWeight:
                                                    FontWeight.bold,
                                                    color:
                                                    _getStrengthColor(),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          LinearProgressIndicator(
                                            value: _getStrengthValue(),
                                            backgroundColor:
                                            Colors.grey.shade200,
                                            valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                _getStrengthColor()),
                                            minHeight: 4,
                                            borderRadius:
                                            BorderRadius.circular(2),
                                          ),
                                          const SizedBox(height: 12),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: [
                                              _buildCriteriaChip(
                                                  '8+ ${t('chars')}',
                                                  _hasMinLength),
                                              _buildCriteriaChip('A-Z',
                                                  _hasUpperCase),
                                              _buildCriteriaChip('a-z',
                                                  _hasLowerCase),
                                              _buildCriteriaChip('0-9',
                                                  _hasNumber),
                                              _buildCriteriaChip('!@#\$%',
                                                  _hasSpecialChar),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],

                                  const SizedBox(height: 20),

                                  // Confirm password
                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    obscureText: _obscureConfirmPassword,
                                    style: GoogleFonts.poppins(
                                      fontSize: isSmallScreen ? 14 : 16,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: t('confirmPassword'),
                                      labelStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: _confirmPasswordHasError
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                      hintText: t('reEnterPassword'),
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: Colors.grey[400],
                                      ),
                                      prefixIcon: Icon(
                                        Icons.lock_outline_rounded,
                                        color: _confirmPasswordHasError
                                            ? Colors.red
                                            : const Color(0xFF0C5F2C),
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: _confirmPasswordHasError
                                              ? Colors.red
                                              : const Color(0xFF0C5F2C),
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscureConfirmPassword =
                                            !_obscureConfirmPassword;
                                          });
                                        },
                                      ),
                                      errorText: _confirmPasswordErrorText,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _confirmPasswordHasError
                                              ? Colors.red
                                              : Colors.grey[300]!,
                                          width: _confirmPasswordHasError ? 2 : 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _confirmPasswordHasError
                                              ? Colors.red
                                              : const Color(0xFF0C5F2C),
                                          width: 2,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: _confirmPasswordHasError
                                          ? Colors.red.withOpacity(0.08)
                                          : const Color(0xFFF9FFF9),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: isSmallScreen ? 14 : 16,
                                        horizontal: 16,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (_confirmPasswordHasError) {
                                        setState(() {
                                          _confirmPasswordHasError = false;
                                          _confirmPasswordErrorText = null;
                                        });
                                      }
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        setState(() {
                                          _confirmPasswordHasError = true;
                                          _confirmPasswordErrorText =
                                              t('pleaseConfirmPassword');
                                        });
                                        return '';
                                      }
                                      if (value !=
                                          _passwordController.text) {
                                        setState(() {
                                          _confirmPasswordHasError = true;
                                          _confirmPasswordErrorText =
                                              t('passwordsDoNotMatch');
                                        });
                                        return '';
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 24),

                                  // Terms and conditions
                                  Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: Checkbox(
                                          value: _agreeToTerms,
                                          onChanged: (value) {
                                            setState(() {
                                              _agreeToTerms = value ?? false;
                                            });
                                          },
                                          activeColor:
                                          const Color(0xFF0C5F2C),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(4),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: Colors.grey[700],
                                            ),
                                            children: [
                                              TextSpan(
                                                  text: t('iAgreeToThe')),
                                              TextSpan(
                                                text: t('termsOfService'),
                                                style: const TextStyle(
                                                  color: Color(0xFF0C5F2C),
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  decoration:
                                                  TextDecoration.underline,
                                                ),
                                              ),
                                              TextSpan(text: t('and')),
                                              TextSpan(
                                                text: t('privacyPolicy'),
                                                style: const TextStyle(
                                                  color: Color(0xFF0C5F2C),
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  decoration:
                                                  TextDecoration.underline,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 30),

                                  // Create account button
                                  SizedBox(
                                    width: double.infinity,
                                    height: 54,
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _signup,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        const Color(0xFF0C5F2C),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor:
                                          AlwaysStoppedAnimation<
                                              Color>(Colors.white
                                              .withOpacity(0.9)),
                                        ),
                                      )
                                          : Text(
                                        t('createAccountBtn'),
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // Sign in link
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        t('alreadyHaveAccount'),
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                              const LoginScreen(),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          t('signIn'),
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color:
                                            const Color(0xFF0C5F2C),
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                            TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),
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
}