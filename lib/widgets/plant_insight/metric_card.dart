import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  String t(BuildContext context, String text) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      return text;
    } else {
      final Map<String, String> urduTranslations = {
        'Water Needs': 'پانی کی ضرورت',
        'Sunlight': 'سورج کی روشنی',
        'Fertilizer': 'کھاد',
        'Health': 'صحت',
        'Moderate': 'معتدل',
        'Low': 'کم',
        'High': 'زیادہ',
        'Regular': 'باقاعدہ',
        'Frequent': 'بار بار',
        'Full sun': 'مکمل دھوپ',
        'Partial sun': 'جزوی دھوپ',
        'Shade': 'سایہ',
        'Indirect light': 'بالواسطہ روشنی',
        'Bright light': 'تیز روشنی',
        'Monthly': 'ماہانہ',
        'Weekly': 'ہفتہ وار',
        'Bi-weekly': 'دو ہفتہ وار',
        'Every 2 weeks': 'ہر 2 ہفتے بعد',
        'Every month': 'ہر مہینے بعد',
        'Twice a year': 'سال میں دو بار',
        'Excellent': 'بہترین',
        'Good': 'اچھا',
        'Average': 'اوسط',
        'Needs attention': 'توجہ کی ضرورت',
        'Healthy': 'صحت مند',
        'Unhealthy': 'غیر صحت مند',
        'Critical': 'نازک',
        'Water Used': 'پانی استعمال شدہ',
        'Active Plants': 'فعال پودے',
        'Avg. Health': 'اوسط صحت',
        'Growth Rate': 'نشوونما کی شرح',
        'Temperature': 'درجہ حرارت',
        'Humidity': 'نمی',
        'Soil Moisture': 'مٹی کی نمی',
        'Light Level': 'روشنی کی سطح',
      };

      return urduTranslations[text] ?? text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    final translatedTitle = t(context, title);
    final translatedSubtitle = t(context, subtitle);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9)),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            translatedTitle,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0C5F2C),
            ),
          ),
          Text(
            translatedSubtitle,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: isDark ? Colors.grey[500] : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}