import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class InsightItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const InsightItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'water_optimization': return 'Water Optimization';
        case 'light_adjustment': return 'Light Adjustment';
        case 'care_tip': return 'Care Tip';
        default: return key;
      }
    } else {
      switch (key) {
        case 'water_optimization': return 'پانی کی اصلاح';
        case 'light_adjustment': return 'روشنی کی ایڈجسٹمنٹ';
        case 'care_tip': return 'دیکھ بھال کی تجویز';
        default: return key;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    // Translate title if it matches known keys
    String translatedTitle = title;
    if (title == 'Water Optimization') {
      translatedTitle = _translate('water_optimization', isUrdu);
    } else if (title == 'Light Adjustment') {
      translatedTitle = _translate('light_adjustment', isUrdu);
    } else if (title == 'Care Tip') {
      translatedTitle = _translate('care_tip', isUrdu);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                translatedTitle,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}