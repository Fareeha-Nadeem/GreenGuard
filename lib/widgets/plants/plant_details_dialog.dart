import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/saved_plants_service.dart';
import '../../screens/plant_details_screen.dart';

class PlantDetailsDialog {
  static void show(
      BuildContext context, {
        required Map<String, dynamic> diagnosis,
        required String docId,
      }) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final plantName = diagnosis['plantName'] ?? 'Unknown Plant';

    String condition = diagnosis['condition'] ?? 'Unknown';

    if (condition.toLowerCase() == 'unhealthy') {
      condition = 'Unhealthy';
    } else if (condition.toLowerCase() == 'healthy') {
      condition = 'Healthy';
    }

    final confidenceRaw = (diagnosis['confidence'] ?? 0.0).toDouble();
    final confidence = (confidenceRaw * 100).toStringAsFixed(2);

    final isHealthy = condition.toLowerCase() == 'healthy';

    String timestampStr = diagnosis['timestamp'] ?? DateTime.now().toIso8601String();
    final timestamp = DateTime.parse(timestampStr);

    final formattedDate = _formatDateTime12Hour(timestamp);

    final imagePath = diagnosis['imagePath'] ?? '';

    String t(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'condition': return 'Condition';
          case 'confidence': return 'Confidence';
          case 'scannedOn': return 'Scanned on';
          case 'close': return 'Close';
          case 'moreDetails': return 'More Details';
          case 'delete': return 'Delete';
          case 'plantRemoved': return 'Plant removed from collection';
          case 'deleteConfirm': return 'Delete this plant?';
          case 'deleteConfirmMsg': return 'This action cannot be undone.';
          case 'cancel': return 'Cancel';
          default: return key;
        }
      } else {
        switch (key) {
          case 'condition': return 'حالت';
          case 'confidence': return 'اعتماد';
          case 'scannedOn': return 'اسکین کی تاریخ';
          case 'close': return 'بند کریں';
          case 'moreDetails': return 'مزید تفصیلات';
          case 'delete': return 'حذف کریں';
          case 'plantRemoved': return 'پودا مجموعہ سے ہٹا دیا گیا';
          case 'deleteConfirm': return 'یہ پودا حذف کریں؟';
          case 'deleteConfirmMsg': return 'یہ عمل واپس نہیں کیا جا سکتا۔';
          case 'cancel': return 'منسوخ کریں';
          default: return key;
        }
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        title: Text(
          plantName,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0C5F2C),
          ),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath.isNotEmpty && File(imagePath).existsSync())
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(imagePath),
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            _infoTile(Icons.health_and_safety, t('condition'), condition, isHealthy ? Colors.green : Colors.orange, isDark),
            const SizedBox(height: 12),
            _infoTile(Icons.analytics, t('confidence'), '$confidence%', Colors.blue, isDark),
            const SizedBox(height: 12),
            _infoTile(Icons.calendar_today, t('scannedOn'), formattedDate, Colors.grey, isDark),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: isDark ? Colors.white70 : const Color(0xFF0C5F2C),
            ),
            child: Text(t('close'), style: GoogleFonts.poppins(fontSize: 14)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlantDetailsScreen(
                    plantName: plantName,
                    diagnosis: diagnosis,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0C5F2C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(t('moreDetails'), style: GoogleFonts.poppins(fontSize: 14)),
          ),
          const SizedBox(height: 8),

          OutlinedButton.icon(
            onPressed: () async {
              if (docId.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cannot delete: Invalid ID')),
                );
                return;
              }

              Navigator.pop(dialogContext);

              final confirm = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (confirmContext) => AlertDialog(
                  backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: Text(
                    t('deleteConfirm'),
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.red),
                  ),
                  content: Text(
                    t('deleteConfirmMsg'),
                    style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(confirmContext, false),
                      child: Text(
                        t('cancel'),
                        style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white70 : const Color(0xFF0C5F2C)),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(confirmContext, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(t('delete'), style: GoogleFonts.poppins(fontSize: 14)),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  await SavedPlantsService.removeDiagnosisById(docId);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(t('plantRemoved')),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              }
            },
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(t('delete'), style: GoogleFonts.poppins(fontSize: 14)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDateTime12Hour(DateTime date) {
    int hour = date.hour;
    int minute = date.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '${date.day}/${date.month}/${date.year} at $hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  static Widget _infoTile(IconData icon, String label, String value, Color iconColor, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        SizedBox(
          width: 85,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey[400] : Colors.black54,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}