import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile/edit_profile_dialog.dart';
import '../widgets/navigation/bottom_nav_bar.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'privacy_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'ai_chatbot_screen.dart';
import '../widgets/scan/scan_page.dart';
import '../screens/splash_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    // Use addPostFrameCallback to ensure widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dataLoaded) {
        _dataLoaded = true;
        final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
        profileProvider.refreshUserData();
        profileProvider.startListeningToPlants();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'profile': return 'Profile';
        case 'plants': return 'Plants';
        case 'joined': return 'Joined';
        case 'today': return 'Today';
        case 'edit_profile': return 'Edit Profile';
        case 'settings': return 'Settings';
        case 'settings_subtitle': return 'App preferences & notifications';
        case 'help_support': return 'Help & Support';
        case 'help_subtitle': return 'FAQs, contact us';
        case 'privacy_security': return 'Privacy & Security';
        case 'privacy_subtitle': return 'Manage your data';
        case 'profile_updated': return 'Profile picture updated!';
        case 'logout': return 'Logout';
        case 'logout_confirm': return 'Are you sure you want to logout?';
        case 'logout_message': return 'Your plants and data will remain saved.';
        case 'cancel': return 'Cancel';
        default: return key;
      }
    } else {
      switch (key) {
        case 'profile': return 'پروفائل';
        case 'plants': return 'پودے';
        case 'joined': return 'شامل ہوئے';
        case 'today': return 'آج';
        case 'edit_profile': return 'پروفائل ترمیم کریں';
        case 'settings': return 'ترتیبات';
        case 'settings_subtitle': return 'ایپ کی ترجیحات اور اطلاعات';
        case 'help_support': return 'مدد اور سپورٹ';
        case 'help_subtitle': return 'عمومی سوالات، ہم سے رابطہ کریں';
        case 'privacy_security': return 'رازداری اور سیکورٹی';
        case 'privacy_subtitle': return 'اپنا ڈیٹا منظم کریں';
        case 'profile_updated': return 'پروفائل تصویر اپ ڈیٹ ہوگئی!';
        case 'logout': return 'لاگ آؤٹ';
        case 'logout_confirm': return 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟';
        case 'logout_message': return 'آپ کے پودے اور ڈیٹا محفوظ رہیں گے۔';
        case 'cancel': return 'منسوخ کریں';
        default: return key;
      }
    }
  }

  Future<void> _logout() async {
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 12),
            Text(_translate('logout', isUrdu), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.red)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_translate('logout_confirm', isUrdu), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(_translate('logout_message', isUrdu), style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_translate('cancel', isUrdu))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(_translate('logout', isUrdu)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', false);
        await FirebaseAuth.instance.signOut();

        // Clear profile data
        final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
        await profileProvider.clearUserData();

        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error logging out: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final profileProvider = Provider.of<ProfileProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (profileProvider.isLoading) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        appBar: AppBar(
          title: Text(_translate('profile', isUrdu)),
          backgroundColor: const Color(0xFF0C5F2C),
        ),
        body: const Center(child: CircularProgressIndicator(color: Color(0xFF0C5F2C))),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            border: const Border(bottom: BorderSide(color: Color(0xFF0C5F2C), width: 2)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                              (route) => false,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : const Color(0xFF0C5F2C), size: 18),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      _translate('profile', isUrdu),
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: isDark ? Colors.white : const Color(0xFF0C5F2C)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9), width: 1),
              ),
              child: Column(
                children: [
                  Consumer<ProfileProvider>(
                    builder: (context, provider, child) {
                      return CircleAvatar(
                        radius: 55,
                        backgroundColor: const Color(0xFFE8F5E9),
                        backgroundImage: provider.getProfileImageProvider(),
                        child: provider.getProfileImageProvider() == null
                            ? const Icon(Icons.person, size: 55, color: Color(0xFF0C5F2C))
                            : null,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profileProvider.getUserName(),
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF0C5F2C)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    profileProvider.getUserEmail(),
                    style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.grey[400] : Colors.grey[500]),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(
                        value: profileProvider.plantCount.toString(),
                        label: _translate('plants', isUrdu),
                        icon: Icons.eco_rounded,
                        color: const Color(0xFF4CAF50),
                        darkMode: isDark,
                      ),
                      Container(width: 1, height: 50, color: isDark ? Colors.grey[800] : Colors.grey[200]),
                      _buildStatItem(
                        value: profileProvider.joinDate.isEmpty ? _translate('today', isUrdu) : profileProvider.joinDate,
                        label: _translate('joined', isUrdu),
                        icon: Icons.calendar_today_rounded,
                        color: const Color(0xFFFF9800),
                        darkMode: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () => EditProfileDialog.show(context: context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(_translate('edit_profile', isUrdu), style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: _translate('settings', isUrdu),
                    subtitle: _translate('settings_subtitle', isUrdu),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
                    darkMode: isDark,
                  ),
                  Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[100]),
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: _translate('help_support', isUrdu),
                    subtitle: _translate('help_subtitle', isUrdu),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpScreen())),
                    darkMode: isDark,
                  ),
                  Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[100]),
                  _buildMenuItem(
                    icon: Icons.privacy_tip_outlined,
                    title: _translate('privacy_security', isUrdu),
                    subtitle: _translate('privacy_subtitle', isUrdu),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyScreen())),
                    darkMode: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _logout,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFF5F5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Colors.red, Colors.redAccent]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_translate('logout', isUrdu), style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.red)),
                            const SizedBox(height: 2),
                            Text(isUrdu ? 'اپلیکیشن سے باہر نکلیں' : 'Exit from the application', style: GoogleFonts.poppins(fontSize: 11, color: Colors.red.shade300)),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.red),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('GreenGuard v1.0', style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.grey[600] : Colors.grey[400])),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
          } else if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ScanPage()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AiChatbotScreen()));
          }
        },
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
    required bool darkMode,
  }) {
    return Column(
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: darkMode ? Colors.white : color)),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: darkMode ? Colors.grey[400] : Colors.grey[600])),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool darkMode,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF0C5F2C).withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF0C5F2C), size: 22)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: darkMode ? Colors.white : Colors.black87)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: darkMode ? Colors.grey[400] : Colors.grey[500])),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: darkMode ? Colors.grey[600] : Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}