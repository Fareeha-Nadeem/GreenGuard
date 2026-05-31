import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import 'home_screen.dart';

class UserPreferenceScreen extends StatefulWidget {
  const UserPreferenceScreen({super.key});

  @override
  State<UserPreferenceScreen> createState() => _UserPreferenceScreenState();
}

class _UserPreferenceScreenState extends State<UserPreferenceScreen> {
  int? _selectedOption;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _options = [
    {
      'index': 0,
      'title': 'I grow plants in Home Gardens',
      'titleUr': 'میں گھریلو باغات میں پودے اگاتا ہوں',
      'icon': Icons.yard_rounded,
      'color': Colors.green,
      'description': 'Perfect for backyard gardens and small spaces',
      'descriptionUr': 'گھریلو باغات اور چھوٹی جگہوں کے لیے بہترین',
    },
    {
      'index': 1,
      'title': 'I grow plants in Fields',
      'titleUr': 'میں کھیتوں میں پودے اگاتا ہوں',
      'icon': Icons.agriculture_rounded,
      'color': Colors.orange,
      'description': 'Large scale farming and commercial growing',
      'descriptionUr': 'بڑے پیمانے پر کاشتکاری اور تجارتی کاشت',
    },
    {
      'index': 2,
      'title': 'I grow plants in Pots',
      'titleUr': 'میں گملوں میں پودے اگاتا ہوں',
      'icon': Icons.local_florist,
      'color': Colors.purple,
      'description': 'Indoor plants, balcony gardening, apartment living',
      'descriptionUr': 'انڈور پودے، بالکونی باغبانی، اپارٹمنٹ میں رہائش',
    },
  ];

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'choose_best': return 'Choose what describes\nyou best';
        case 'select_environment': return 'Select your primary plant growing environment';
        case 'skip': return 'Skip';
        case 'next': return 'Next';
        case 'personalized_experience': return 'Get personalized experience';
        default: return key;
      }
    } else {
      switch (key) {
        case 'choose_best': return 'وہ انتخاب کریں جو آپ کو\nبہترین بیان کرتا ہے';
        case 'select_environment': return 'اپنا بنیادی پودوں کا بڑھنے والا ماحول منتخب کریں';
        case 'skip': return 'چھوڑیں';
        case 'next': return 'اگلا';
        case 'personalized_experience': return 'ذاتی نوعیت کا تجربہ حاصل کریں';
        default: return key;
      }
    }
  }

  void _savePreferenceAndProceed() async {
    if (_selectedOption == null) return;

    // Show loading indicator
    setState(() {
      _isLoading = true;
    });

    try {
      // Save preference to SharedPreferences FIRST
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasCompletedPreferences', true);
      await prefs.setInt('userPreference', _selectedOption!);

      // Save to Firestore in background
      final user = FirebaseAuth.instance.currentUser;
      final selectedData = _options.firstWhere((opt) => opt['index'] == _selectedOption);

      if (user != null) {
        FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'growingEnvironment': selectedData['title'],
          'preferenceSetAt': FieldValue.serverTimestamp(),
          'hasCompletedPreferences': true,
        }, SetOptions(merge: true))
            .catchError((e) => print('Firestore save error: $e'));
      }

      // Load profile data
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      await profileProvider.refreshUserData();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      print('Error saving preference: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _skipAndProceed() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasCompletedPreferences', true);

      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      await profileProvider.refreshUserData();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      print('Error in skip: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Skip button at top right
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _isLoading ? null : _skipAndProceed,
                          child: Text(
                            _translate('skip', isUrdu),
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Title
                    Text(
                      _translate('choose_best', isUrdu),
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _translate('select_environment', isUrdu),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C5F2C).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 14, color: const Color(0xFF0C5F2C)),
                          const SizedBox(width: 4),
                          Text(
                            _translate('personalized_experience', isUrdu),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF0C5F2C),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Options
                    ..._options.map((option) => _buildOptionCard(
                      option: option,
                      isSelected: _selectedOption == option['index'],
                      isDark: isDark,
                      isUrdu: isUrdu,
                      onTap: _isLoading ? null : () {
                        setState(() {
                          _selectedOption = option['index'];
                        });
                      },
                    )),

                    const SizedBox(height: 40),

                    // Next Button
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: _selectedOption != null && !_isLoading
                            ? const LinearGradient(
                          colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
                        )
                            : null,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: _selectedOption != null && !_isLoading
                            ? [
                          BoxShadow(
                            color: const Color(0xFF0C5F2C).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                            : null,
                      ),
                      child: ElevatedButton(
                        onPressed: (_selectedOption != null && !_isLoading)
                            ? _savePreferenceAndProceed
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (_selectedOption != null && !_isLoading)
                              ? Colors.transparent
                              : (isDark ? Colors.grey[800] : Colors.grey[300]),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 56),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : Text(
                          _translate('next', isUrdu),
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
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
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required Map<String, dynamic> option,
    required bool isSelected,
    required bool isDark,
    required bool isUrdu,
    required VoidCallback? onTap,
  }) {
    final title = isUrdu ? option['titleUr'] : option['title'];
    final description = isUrdu ? option['descriptionUr'] : option['description'];
    final color = option['color'] as Color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
            colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: isSelected
              ? null
              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? color
                : (isDark ? Colors.grey[800]! : Colors.grey[200]!),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
              : [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : null,
                color: isSelected ? null : color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                option['icon'] as IconData,
                color: isSelected ? Colors.white : color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Check icon
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}