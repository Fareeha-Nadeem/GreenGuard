import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  String t(BuildContext context, String text) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: true);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      return text;
    } else {
      final Map<String, String> urduTranslations = {
        'Scan Plant': 'پودے کو اسکین کریں',
        'Identify diseases': 'بیماریوں کی شناخت کریں',
        'My Garden': 'میرا باغ',
        'View all plants': 'تمام پودے دیکھیں',
        'Water Tracker': 'پانی ٹریکر',
        'Track watering': 'پانی دینے کو ٹریک کریں',
        'Care Calendar': 'دیکھ بھال کیلنڈر',
        'Set reminders': 'یاد دہانیاں مقرر کریں',
        'Plant Insights': 'پودوں کی بصیرت',
        'View analytics': 'تجزیہ دیکھیں',
        'Help Center': 'مدد مرکز',
        'Get support': 'مدد حاصل کریں',
        'Settings': 'ترتیبات',
        'Customize app': 'ایپ کو اپنی مرضی کے مطابق بنائیں',
        'Privacy': 'رازداری',
        'Manage data': 'ڈیٹا منظم کریں',
        'Share App': 'ایپ شیئر کریں',
        'Invite friends': 'دوستوں کو مدعو کریں',
        'Rate App': 'ایپ کو ریٹ کریں',
        'Leave feedback': 'رائے دیں',
        'About': 'تعارف',
        'App info': 'ایپ کی معلومات',
        'Notifications': 'اطلاعات',
        'Manage alerts': 'اطلاعات منظم کریں',
        'Profile': 'پروفائل',
        'Edit profile': 'پروفائل میں ترمیم کریں',
        'Logout': 'لاگ آؤٹ',
        'Sign out': 'سائن آؤٹ',
        'Disease Detector': 'بیماری کا پتہ لگانے والا',
        'Check health': 'صحت چیک کریں',
        'View tasks': 'کام دیکھیں',
        'Analytics': 'تجزیہ',
      };
      return urduTranslations[text] ?? text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withAlpha(isDark ? 51 : 26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                t(context, title),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                t(context, subtitle),
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}