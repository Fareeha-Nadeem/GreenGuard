import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class StatIcon extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const StatIcon({
    super.key,
    required this.value,
    required this.label,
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
        'Avg. Health': 'اوسط صحت',
        'Active Plants': 'فعال پودے',
        'Water Used': 'پانی استعمال شدہ',
        'Total Plants': 'کل پودے',
        'Tasks Completed': 'مکمل شدہ کام',
        'Reminders': 'یاد دہانیاں',
        'Growth Rate': 'نشوونما کی شرح',
        'Success Rate': 'کامیابی کی شرح',
        'Days Active': 'فعال دن',
        'Plants Saved': 'محفوظ شدہ پودے',
        'Diagnoses': 'تشخص',
        'Scans': 'اسکینز',
        'Care Tips': 'دیکھ بھال کی تجاویز',
        'Waterings': 'پانی دینے کی تعداد',
        'Fertilizations': 'کھاد ڈالنے کی تعداد',
        'Prunings': 'کٹائی کی تعداد',
        'Repottings': 'دوبارہ گملے میں لگانے کی تعداد',
      };

      return urduTranslations[text] ?? text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final translatedLabel = t(context, label);

    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withAlpha(30),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          translatedLabel,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}