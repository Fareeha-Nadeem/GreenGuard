import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import 'action_card.dart';
import '../../screens/disease_detector_screen.dart';
import '../../screens/care_calendar_screen.dart';
import '../../screens/plant_insights_screen.dart';

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  String t(BuildContext context, String key) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: true);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      switch (key) {
        case 'quickActions': return 'Quick Actions';
        case 'diseaseDetector': return 'Disease Detector';
        case 'checkHealth': return 'Check health';
        case 'careCalendar': return 'Care Calendar';
        case 'viewTasks': return 'View tasks';
        case 'plantInsights': return 'Plant Insights';
        case 'analytics': return 'Analytics';
        default: return key;
      }
    } else {
      switch (key) {
        case 'quickActions': return 'فوری اعمال';
        case 'diseaseDetector': return 'بیماری کا پتہ لگانے والا';
        case 'checkHealth': return 'صحت چیک کریں';
        case 'careCalendar': return 'دیکھ بھال کیلنڈر';
        case 'viewTasks': return 'کام دیکھیں';
        case 'plantInsights': return 'پودوں کی بصیرت';
        case 'analytics': return 'تجزیہ';
        default: return key;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2A1A) : const Color(0xFFF0FFF4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0C5F2C).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t(context, 'quickActions'),
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          // Action Cards Grid
          SizedBox(
            height: 130,
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.85,
              children: [
                ActionCard(
                  icon: Icons.medical_services_rounded,
                  title: t(context, 'diseaseDetector'),
                  subtitle: t(context, 'checkHealth'),
                  color: const Color(0xFFFF9800),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DiseaseDetectorScreen(),
                      ),
                    );
                  },
                ),
                ActionCard(
                  icon: Icons.calendar_today_rounded,
                  title: t(context, 'careCalendar'),
                  subtitle: t(context, 'viewTasks'),
                  color: const Color(0xFF9C27B0),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CareCalendarScreen(),
                      ),
                    );
                  },
                ),
                ActionCard(
                  icon: Icons.insights_rounded,
                  title: t(context, 'plantInsights'),
                  subtitle: t(context, 'analytics'),
                  color: const Color(0xFF4CAF50),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PlantInsightsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}