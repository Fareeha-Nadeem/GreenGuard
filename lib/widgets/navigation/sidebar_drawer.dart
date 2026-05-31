import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenguard/screens/saved_plants_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/profile_provider.dart';
import '../../screens/settings_screen.dart';
import '../../screens/saved_plants_screen.dart';
import '../../screens/disease_detector_screen.dart';
import '../../screens/plant_insights_screen.dart';
import '../../screens/care_calendar_screen.dart';
import '../../screens/reminders_screen.dart';
import '../../screens/database_management_screen.dart';
import '../profile/edit_profile_dialog.dart';
import 'module_item.dart';
import '../../screens/water_tracker_screen.dart';
import '../../screens/login_screen.dart';
import '../../widgets/scan/scan_page.dart';
import '../../screens/profile_screen.dart';

class SidebarDrawer extends StatelessWidget {
  final Function(int) onPageChange;
  final VoidCallback onLogout;
  final List<Map<String, dynamic>> plants;

  const SidebarDrawer({
    super.key,
    required this.onPageChange,
    required this.onLogout,
    required this.plants,
  });

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'user': return 'USER';
        case 'profile': return 'Profile';
        case 'settings': return 'Settings';
        case 'modules': return 'MODULES';
        case 'home': return 'Home';
        case 'scan_plant': return 'Scan Plant';
        case 'disease_detector': return 'Disease Detector';
        case 'plant_insights': return 'Plant Insights';
        case 'care_calendar': return 'Care Calendar';
        case 'all_plants': return 'All Plants';
        case 'reminders': return 'Reminders';
        case 'database': return 'Database';
        case 'water_tracker': return 'Water Tracker';
        case 'logout': return 'Logout';
        default: return key;
      }
    } else {
      switch (key) {
        case 'user': return 'صارف';
        case 'profile': return 'پروفائل';
        case 'settings': return 'ترتیبات';
        case 'modules': return 'ماڈیولز';
        case 'home': return 'ہوم';
        case 'scan_plant': return 'پودے کو اسکین کریں';
        case 'disease_detector': return 'بیماری کا پتہ لگانے والا';
        case 'plant_insights': return 'پودوں کی بصیرت';
        case 'care_calendar': return 'دیکھ بھال کا کیلنڈر';
        case 'all_plants': return 'تمام پودے';
        case 'reminders': return 'یاد دہانیاں';
        case 'database': return 'ڈیٹابیس';
        case 'water_tracker': return 'پانی ٹریکر';
        case 'logout': return 'لاگ آؤٹ';
        default: return key;
      }
    }
  }

  void _showLogoutDialog(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 8,
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)]),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 12, spreadRadius: 2)],
                ),
                child: const Icon(Icons.logout_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                isUrdu ? 'لاگ آؤٹ' : 'Logout',
                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF0C5F2C)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isUrdu ? 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟' : 'Are you sure you want to logout?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[700]),
              ),
              const SizedBox(height: 8),
              Text(
                isUrdu ? 'آپ کا ڈیٹا محفوظ رہے گا۔' : 'Your plants and data will remain saved.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[500] : Colors.grey[500]),
              ),
            ],
          ),
          actions: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isDark ? Colors.grey[600]! : Colors.grey[400]!),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                child: Text(isUrdu ? 'منسوخ کریں' : 'Cancel', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);

                  try {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('is_logged_in', false);
                    await FirebaseAuth.instance.signOut();
                    Provider.of<ProfileProvider>(context, listen: false).clearUserData();

                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                            (route) => false,
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error logging out: $e'),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  elevation: 3,
                ),
                child: Text(isUrdu ? 'لاگ آؤٹ' : 'Logout', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final profileProvider = Provider.of<ProfileProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [const Color(0xFF0C5F2C), const Color(0xFF4CAF50).withOpacity(0.8)]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Consumer<ProfileProvider>(
                  builder: (context, provider, child) {
                    return CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      backgroundImage: provider.getProfileImageProvider(),
                      child: provider.getProfileImageProvider() == null ? const Icon(Icons.person_rounded, size: 30, color: Color(0xFF0C5F2C)) : null,
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(profileProvider.getUserName(), style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                Text(profileProvider.getUserEmail(), style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.only(left: 16, top: 10, bottom: 5), child: Text(_translate('user', isUrdu), style: const TextStyle(color: Colors.grey, fontSize: 12))),
          ModuleItem(icon: Icons.person, title: _translate('profile', isUrdu), onTap: () { Navigator.pop(context); EditProfileDialog.show(context: context); }),
          ModuleItem(icon: Icons.settings, title: _translate('settings', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())); }),
          const Divider(),
          Padding(padding: const EdgeInsets.only(left: 16, top: 10, bottom: 5), child: Text(_translate('modules', isUrdu), style: const TextStyle(color: Colors.grey, fontSize: 12))),
          ModuleItem(icon: Icons.home, title: _translate('home', isUrdu), onTap: () { Navigator.pop(context); onPageChange(0); }),

          ModuleItem(
            icon: Icons.camera_alt,
            title: _translate('scan_plant', isUrdu),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ScanPage()),
              );
            },
          ),

          ModuleItem(icon: Icons.person, title: _translate('profile', isUrdu), onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }),
          ModuleItem(icon: Icons.medical_services, title: _translate('disease_detector', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const DiseaseDetectorScreen())); }),
          ModuleItem(icon: Icons.insights, title: _translate('plant_insights', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const PlantInsightsScreen())); }),
          ModuleItem(icon: Icons.calendar_today, title: _translate('care_calendar', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const CareCalendarScreen())); }),
          ModuleItem(
            icon: Icons.water_drop,
            title: _translate('water_tracker', isUrdu),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WaterTrackerScreen()),
              );
            },
          ),
          ModuleItem(icon: Icons.list, title: _translate('all_plants', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedPlantsScreen())); }),
          ModuleItem(icon: Icons.notifications_active, title: _translate('reminders', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const RemindersScreen())); }),
          ModuleItem(icon: Icons.storage, title: _translate('database', isUrdu), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const DatabaseManagementScreen())); }),
          const Divider(),
          ModuleItem(icon: Icons.logout, title: _translate('logout', isUrdu), onTap: () => _showLogoutDialog(context), iconColor: Colors.red, textColor: Colors.red),
          Padding(padding: const EdgeInsets.all(16), child: Text('GreenGuard v1.0', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}