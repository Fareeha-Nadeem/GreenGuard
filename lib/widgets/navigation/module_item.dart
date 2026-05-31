import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class ModuleItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const ModuleItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  String t(BuildContext context, String text) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      return text;
    } else {
      final Map<String, String> urduTranslations = {
        'Dashboard': 'ڈیش بورڈ',
        'My Plants': 'میرے پودے',
        'Plant Scan': 'پودے کو اسکین کریں',
        'Care Calendar': 'دیکھ بھال کیلنڈر',
        'Water Tracker': 'پانی ٹریکر',
        'Plant Insights': 'پودوں کی بصیرت',
        'Disease Detector': 'بیماری کا پتہ لگانے والا',
        'Reminders': 'یاد دہانیاں',
        'Settings': 'ترتیبات',
        'Help & Support': 'مدد اور معاونت',
        'Privacy & Security': 'رازداری اور سیکیورٹی',
        'About': 'تعارف',
        'Share App': 'ایپ شیئر کریں',
        'Rate App': 'ایپ کو ریٹ کریں',
        'Logout': 'لاگ آؤٹ',
        'Profile': 'پروفائل',
        'Edit Profile': 'پروفائل میں ترمیم کریں',
        'Notifications': 'اطلاعات',
        'Language': 'زبان',
        'Theme': 'تھیم',
        'Dark Mode': 'ڈارک موڈ',
        'Light Mode': 'لائٹ موڈ',
        'FAQ': 'عمومی سوالات',
        'Contact Us': 'ہم سے رابطہ کریں',
        'Terms of Service': 'سروس کی شرائط',
        'Privacy Policy': 'رازداری کی پالیسی',
        'Data Management': 'ڈیٹا مینجمنٹ',
        'Export Data': 'ڈیٹا ایکسپورٹ کریں',
        'Clear Cache': 'کیشے صاف کریں',
        'Plant Library': 'پودوں کی لائبریری',
        'Growth Tracker': 'نشوونما ٹریکر',
        'Weather': 'موسم',
        'Community': 'کمیونٹی',
        'Tips & Guides': 'ٹپس اور گائیڈز',
        'My Garden': 'میرا باغ',
        'Favorites': 'پسندیدہ',
        'History': 'تاریخ',
        'Statistics': 'اعداد و شمار',
        'Reports': 'رپورٹس',
        'Backup': 'بیک اپ',
        'Restore': 'بحال کریں',
        'Account': 'اکاؤنٹ',
        'Security': 'سیکیورٹی',
      };

      return urduTranslations[text] ?? text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? const Color(0xFF0C5F2C),
      ),
      title: Text(
        t(context, title),
        style: GoogleFonts.poppins(
          color: textColor ?? (isDark ? Colors.white : Colors.black87),
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );
  }
}