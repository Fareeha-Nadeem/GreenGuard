import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';
import '../../screens/ai_chatbot_screen.dart';
import '../../screens/profile_screen.dart';
import '../../widgets/scan/scan_page.dart';
import '../../screens/home_screen.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'home': return 'Home';
        case 'scan': return 'Scan';
        case 'ai': return 'AI';
        case 'profile': return 'Profile';
        default: return key;
      }
    } else {
      switch (key) {
        case 'home': return 'ہوم';
        case 'scan': return 'اسکین';
        case 'ai': return 'اے آئی';
        case 'profile': return 'پروفائل';
        default: return key;
      }
    }
  }

  void _onTabTapped(BuildContext context, int index) {
    if (currentIndex == index) return;

    if (index == 0) {
      // HOME TAB
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
      );
    } else if (index == 1) {
      // SCAN TAB
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const ScanPage()),
            (route) => false,
      );
    } else if (index == 2) {
      // AI TAB
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const AiChatbotScreen()),
      );
    } else if (index == 3) {
      // PROFILE TAB
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) => _onTabTapped(context, index),
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          selectedItemColor: const Color(0xFF0C5F2C),
          unselectedItemColor: isDark ? Colors.grey[500] : Colors.grey[500],
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: [
            // INDEX 0 - HOME TAB
            BottomNavigationBarItem(
              icon: Icon(
                Icons.home_rounded,
                color: currentIndex == 0 ? const Color(0xFF0C5F2C) : (isDark ? Colors.grey[500] : Colors.grey[500]),
                size: 24,
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C5F2C).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.home_rounded,
                  color: Color(0xFF0C5F2C),
                  size: 24,
                ),
              ),
              label: _translate('home', isUrdu),
            ),

            // INDEX 1 - SCAN TAB
            BottomNavigationBarItem(
              icon: Icon(
                Icons.camera_alt_rounded,
                color: currentIndex == 1 ? const Color(0xFF0C5F2C) : (isDark ? Colors.grey[500] : Colors.grey[500]),
                size: 24,
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C5F2C).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Color(0xFF0C5F2C),
                  size: 24,
                ),
              ),
              label: _translate('scan', isUrdu),
            ),

            // INDEX 2 - AI TAB
            BottomNavigationBarItem(
              icon: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: currentIndex == 2
                          ? const LinearGradient(
                        colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                          : null,
                      shape: BoxShape.circle,
                      boxShadow: currentIndex == 2
                          ? [
                        BoxShadow(
                          color: const Color(0xFF0C5F2C).withOpacity(0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                          : null,
                    ),
                    child: Icon(
                      Icons.terminal_rounded,
                      color: currentIndex == 2 ? Colors.white : (isDark ? Colors.grey[500] : Colors.grey[500]),
                      size: currentIndex == 2 ? 26 : 24,
                    ),
                  ),
                  if (currentIndex == 2)
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.star, size: 6, color: Colors.white),
                      ),
                    ),
                ],
              ),
              label: _translate('ai', isUrdu),
            ),

            // INDEX 3 - PROFILE TAB
            BottomNavigationBarItem(
              icon: Icon(
                Icons.person_rounded,
                color: currentIndex == 3 ? const Color(0xFF0C5F2C) : (isDark ? Colors.grey[500] : Colors.grey[500]),
                size: 24,
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C5F2C).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF0C5F2C),
                  size: 24,
                ),
              ),
              label: _translate('profile', isUrdu),
            ),
          ],
        ),
      ),
    );
  }
}