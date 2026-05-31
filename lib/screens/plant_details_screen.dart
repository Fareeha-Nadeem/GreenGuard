import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';

class PlantDetailsScreen extends StatelessWidget {
  final String plantName;
  final Map<String, dynamic> diagnosis;

  const PlantDetailsScreen({
    super.key,
    required this.plantName,
    required this.diagnosis,
  });

  String _formatTime12Hour(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  String _formatDateTime12Hour(DateTime date, bool isUrdu) {
    String at = isUrdu ? 'بجے' : 'at';
    return '${date.day}/${date.month}/${date.year} $at ${_formatTime12Hour(date)}';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    String rawCondition = diagnosis['condition'] ?? 'Unknown';

    String displayCondition = rawCondition;
    bool isHealthy = false;

    if (rawCondition.toLowerCase() == 'healthy') {
      displayCondition = 'Healthy';
      isHealthy = true;
    } else if (rawCondition.toLowerCase() == 'unhealthy') {
      displayCondition = 'Unhealthy';
      isHealthy = false;
    } else if (rawCondition.toLowerCase().contains('healthy')) {
      displayCondition = 'Healthy';
      isHealthy = true;
    } else if (rawCondition.toLowerCase().contains('unhealthy')) {
      displayCondition = 'Unhealthy';
      isHealthy = false;
    } else {
      displayCondition = rawCondition;
      isHealthy = !rawCondition.toLowerCase().contains('disease');
    }

    final confidence = (diagnosis['confidence'] * 100).toStringAsFixed(2);
    final imagePath = diagnosis['imagePath'];
    final timestamp = DateTime.parse(diagnosis['timestamp']);

    final formattedDate = _formatDateTime12Hour(timestamp, isUrdu);
    final accentColor = isHealthy ? Colors.green.shade700 : Colors.orange.shade700;

    String t(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'confidence': return 'Confidence';
          case 'scannedOn': return 'Scanned on';
          case 'healthStatus': return 'Health Status';
          case 'healthy': return 'Healthy';
          case 'needsAttention': return 'Needs attention';
          case 'helpfulTip': return 'Helpful Tip';
          case 'healthyTip': return 'Keep up the great care! Regular monitoring will keep your plant thriving.';
          case 'needsAttentionTip': return 'Follow the care suggestions to help your plant recover. Check watering and sunlight.';
          default: return key;
        }
      } else {
        switch (key) {
          case 'confidence': return 'اعتماد';
          case 'scannedOn': return 'اسکین کی تاریخ';
          case 'healthStatus': return 'صحت کی حالت';
          case 'healthy': return 'صحت مند';
          case 'needsAttention': return 'توجہ کی ضرورت';
          case 'helpfulTip': return 'مددگار مشورہ';
          case 'healthyTip': return 'زبردست دیکھ بھال جاری رکھیں! باقاعدہ نگرانی آپ کے پودے کو فروغ دیتی رہے گی۔';
          case 'needsAttentionTip': return 'اپنے پودے کو بحال کرنے میں مدد کے لیے دیکھ بھال کی تجاویز پر عمل کریں۔ پانی دینے اور سورج کی روشنی کی جانچ کریں۔';
          default: return key;
        }
      }
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text(plantName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section with shadow
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: imagePath != null && imagePath.isNotEmpty && File(imagePath).existsSync()
                      ? Image.file(File(imagePath), height: 220, width: double.infinity, fit: BoxFit.cover)
                      : Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accentColor.withOpacity(0.2), accentColor.withOpacity(0.05)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(Icons.eco_rounded, size: 80, color: accentColor),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Plant name and condition badge
            Text(
              plantName,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: accentColor.withOpacity(0.3)),
              ),
              child: Text(
                displayCondition,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Colorful info cards
            _buildColorfulCard(
              title: t('confidence'),
              value: '$confidence%',
              icon: Icons.analytics,
              color: Colors.blue,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildColorfulCard(
              title: t('scannedOn'),
              value: formattedDate,
              icon: Icons.calendar_today,
              color: Colors.purple,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildColorfulCard(
              title: t('healthStatus'),
              value: displayCondition,
              icon: Icons.health_and_safety,
              color: accentColor,
              isDark: isDark,
            ),
            const SizedBox(height: 30),

            // Helpful tip card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentColor.withOpacity(0.08), isDark ? const Color(0xFF1E1E1E) : Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: accentColor.withOpacity(0.25), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.lightbulb, color: accentColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('helpfulTip'),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isHealthy ? t('healthyTip') : t('needsAttentionTip'),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            height: 1.4,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildColorfulCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.08), isDark ? const Color(0xFF1E1E1E) : Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}