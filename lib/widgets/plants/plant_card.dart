import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import 'plant_details_dialog.dart';

class PlantCard extends StatelessWidget {
  final Map<String, dynamic> diagnosis;
  final String docId;

  const PlantCard({
    super.key,
    required this.diagnosis,
    required this.docId,
  });

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'confidence': return 'Confidence';
        default: return key;
      }
    } else {
      switch (key) {
        case 'confidence': return 'اعتماد';
        default: return key;
      }
    }
  }

  String _formatTime12Hour(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final plantName = diagnosis['plantName'] ?? 'Unknown';

    String rawCondition = diagnosis['condition'] ?? 'Unknown';

    String displayCondition = rawCondition;
    bool isHealthy = false;

    if (rawCondition.toLowerCase() == 'healthy') {
      displayCondition = 'Healthy';
      isHealthy = true;
    } else if (rawCondition.toLowerCase() == 'unhealthy') {
      displayCondition = 'Unhealthy';
      isHealthy = false;
    } else {
      if (rawCondition.toLowerCase().contains('healthy')) {
        displayCondition = 'Healthy';
        isHealthy = true;
      } else if (rawCondition.toLowerCase().contains('unhealthy')) {
        displayCondition = 'Unhealthy';
        isHealthy = false;
      } else {
        displayCondition = rawCondition;
        isHealthy = !rawCondition.toLowerCase().contains('disease');
      }
    }

    final imagePath = diagnosis['imagePath'];
    final confidence = (diagnosis['confidence'] ?? 0.0) * 100;
    final confidenceStr = confidence.toStringAsFixed(1);

    return GestureDetector(
      onTap: () {
        PlantDetailsDialog.show(
          context,
          diagnosis: diagnosis,
          docId: docId,
        );
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isDark ? Colors.grey[800]! : const Color(0xFFE8F5E9),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(13),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: (isHealthy ? Colors.green : Colors.orange).withOpacity(0.15),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: Center(
                child: imagePath != null && imagePath.isNotEmpty && File(imagePath).existsSync()
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(imagePath),
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                )
                    : Icon(
                  Icons.eco_rounded,
                  color: isHealthy ? Colors.green : Colors.orange,
                  size: 40,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plantName,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    displayCondition,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isHealthy ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_translate('confidence', isUrdu)}: $confidenceStr%',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}