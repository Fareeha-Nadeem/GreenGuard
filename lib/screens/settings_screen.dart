import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../services/saved_plants_service.dart';
import '../services/notification_service.dart';
import 'package:cross_file/cross_file.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'English';

  final List<String> _languages = ['English', 'Urdu'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
    });
  }

  Future<void> _shareApp() async {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    // Show options dialog
    final option = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isUrdu ? 'شیئر کریں' : 'Share'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.link, color: Colors.blue),
              title: Text(isUrdu ? 'ایپ لنک شیئر کریں' : 'Share App Link'),
              onTap: () => Navigator.pop(context, 'link'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isUrdu ? 'منسوخ کریں' : 'Cancel'),
          ),
        ],
      ),
    );

    if (option == null) return;

    if (option == 'link') {
      // Share link
      final String shareText = isUrdu
          ? '🌿 گرین گارڈ - آپ کا پلانٹ کیئر اسسٹنٹ!\n\nاپنے پودوں کو صحت مند رکھیں۔\nhttps://play.google.com/store/apps/details?id=com.greenguard.app'
          : '🌿 Green Guard - Your Plant Care Assistant!\n\nKeep your plants healthy.\nhttps://play.google.com/store/apps/details?id=com.greenguard.app';

      await Share.share(shareText);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isUrdu ? 'لنک شیئر کر دیا گیا!' : 'Link shared!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      await _shareApkFile(isUrdu);
    }
  }

  Future<void> _shareApkFile(bool isUrdu) async {
    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
              const SizedBox(width: 12),
              Text(isUrdu ? 'APK تیار ہو رہا ہے...' : 'Preparing APK...'),
            ],
          ),
          backgroundColor: Colors.teal,
          duration: const Duration(seconds: 2),
        ),
      );

      final String packageName = 'com.greenguard.app';

      final Directory? externalDir = await getExternalStorageDirectory();

      if (externalDir != null) {
        final apkFile = File('${externalDir.path}/greenguard.apk');

        if (await apkFile.exists()) {
          final XFile xFile = XFile(apkFile.path);
          await Share.shareXFiles([xFile], text: isUrdu ? 'گرین گارڈ ایپ' : 'Green Guard App');
        } else {
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isUrdu
                    ? 'APK فائل نہیں ملی۔ پہلے "flutter build apk --release" چلائیں'
                    : 'APK file not found. Run "flutter build apk --release" first',
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isUrdu ? 'APK شیئر کرنے کا طریقہ دستیاب نہیں' : 'APK sharing method not available'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${isUrdu ? 'خرابی:' : 'Error:'} $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showRateDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    int selectedRating = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(
                color: isDark ? Colors.green.shade700.withOpacity(0.5) : Colors.transparent,
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.eco_rounded, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  isUrdu ? 'ایپ کو ریٹ کریں' : 'Rate Green Guard',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isUrdu
                      ? 'اگر آپ ہماری ایپ استعمال کر کے خوش ہیں تو براہ کرم ہمیں ریٹ کریں'
                      : 'If you enjoy using our app, please take a moment to rate it.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedRating = index + 1;
                        });
                        Future.delayed(const Duration(milliseconds: 500), () {
                          Navigator.pop(context);
                          String message = isUrdu
                              ? '${selectedRating} ستاروں کی ریٹنگ کا شکریہ!'
                              : 'Thank you for rating $selectedRating stars!';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                message,
                                style: const TextStyle(fontSize: 14),
                              ),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            index < selectedRating ? Icons.star_rounded : Icons.star_border_rounded,
                            color: index < selectedRating ? Colors.amber : (isDark ? Colors.grey[600] : Colors.grey[400]),
                            size: 30,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    isUrdu ? 'بعد میں' : 'Maybe Later',
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white70 : Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _resetToDefault() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isUrdu ? 'ترتیبات دوبارہ ترتیب دیں' : 'Reset Settings',
          style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87),
        ),
        content: Text(
          isUrdu
              ? 'کیا آپ تمام ترتیبات کو پہلے جیسی کرنا چاہتے ہیں؟'
              : 'Reset all settings to their default values?',
          style: GoogleFonts.poppins(color: isDark ? Colors.grey[400] : Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              isUrdu ? 'منسوخ کریں' : 'Cancel',
              style: GoogleFonts.poppins(color: isDark ? Colors.white70 : const Color(0xFF0C5F2C)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(isUrdu ? 'دوبارہ ترتیب دیں' : 'Reset'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Reset theme to light mode
    if (themeProvider.isDarkMode) {
      themeProvider.toggleTheme();
    }

    // Reset language to English
    localeProvider.setLocale(const Locale('en'));

    // Update selected language display
    setState(() {
      _selectedLanguage = 'English';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isUrdu ? 'ترتیبات دوبارہ ترتیب دی گئیں' : 'Settings reset to default'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    String t(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'settings': return 'Settings';
          case 'preferences': return 'Preferences';
          case 'darkMode': return 'Dark Mode';
          case 'language': return 'Language';
          case 'about': return 'About';
          case 'appVersion': return 'App Version';
          case 'rateApp': return 'Rate App';
          case 'shareApp': return 'Share App';
          case 'resetToDefault': return 'Reset to Default';
          default: return key;
        }
      } else {
        switch (key) {
          case 'settings': return 'ترتیبات';
          case 'preferences': return 'ترجیحات';
          case 'darkMode': return 'ڈارک موڈ';
          case 'language': return 'زبان';
          case 'about': return 'تعارف';
          case 'appVersion': return 'ایپ ورژن';
          case 'rateApp': return 'ایپ کو ریٹ کریں';
          case 'shareApp': return 'ایپ شیئر کریں';
          case 'resetToDefault': return 'پہلے جیسا کریں';
          default: return key;
        }
      }
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(t('settings'), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: const Color(0xFF0C5F2C),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(t('preferences'), isDark),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(isDark),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.dark_mode_rounded, color: const Color(0xFF0C5F2C)),
                    title: Text(t('darkMode'), style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                    trailing: Switch(
                      value: isDark,
                      onChanged: (value) => themeProvider.toggleTheme(),
                      activeColor: const Color(0xFF0C5F2C),
                    ),
                  ),
                  Divider(color: isDark ? Colors.grey[800] : Colors.grey[200]),
                  ListTile(
                    leading: Icon(Icons.language_rounded, color: const Color(0xFF0C5F2C)),
                    title: Text(t('language'), style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      localeProvider.getDisplayLanguage(),
                      style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                    ),
                    trailing: DropdownButton<String>(
                      value: localeProvider.currentLanguageCode == 'en' ? 'English' : 'Urdu',
                      items: const [
                        DropdownMenuItem(value: 'English', child: Text('English')),
                        DropdownMenuItem(value: 'Urdu', child: Text('Urdu')),
                      ],
                      onChanged: (value) {
                        if (value == 'English') {
                          localeProvider.setLocale(const Locale('en'));
                        } else {
                          localeProvider.setLocale(const Locale('ur'));
                        }
                        setState(() {});
                      },
                      dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),


            _buildSectionTitle(t('about'), isDark),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(isDark),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.info_rounded, color: const Color(0xFF0C5F2C)),
                    title: Text(t('appVersion'), style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                    trailing: Text('1.0.0', style: GoogleFonts.poppins(color: isDark ? Colors.grey[400] : Colors.grey[600])),
                  ),
                  Divider(color: isDark ? Colors.grey[800] : Colors.grey[200]),
                  ListTile(
                    leading: Icon(Icons.star_rounded, color: Colors.amber),
                    title: Text(t('rateApp'), style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: _showRateDialog,
                  ),
                  Divider(color: isDark ? Colors.grey[800] : Colors.grey[200]),
                  ListTile(
                    leading: Icon(Icons.share_rounded, color: Colors.teal),
                    title: Text(t('shareApp'), style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.share, color: Colors.teal),
                    onTap: _shareApp,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            Center(
              child: ElevatedButton.icon(
                onPressed: _resetToDefault,
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(t('resetToDefault')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : const Color(0xFF0C5F2C),
      ),
    );
  }

  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FFF9),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9),
      ),
    );
  }
}