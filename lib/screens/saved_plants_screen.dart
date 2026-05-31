import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../services/saved_plants_service.dart';
import '../widgets/plants/plant_details_dialog.dart';

class SavedPlantsScreen extends StatefulWidget {
  const SavedPlantsScreen({super.key});

  @override
  State<SavedPlantsScreen> createState() => _SavedPlantsScreenState();
}

class _SavedPlantsScreenState extends State<SavedPlantsScreen> {
  List<Map<String, dynamic>> _diagnoses = [];
  bool _isLoading = true;
  late Stream<List<Map<String, dynamic>>> _plantsStream;

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'my_saved_plants': return 'My Saved Plants';
        case 'no_saved_plants': return 'No saved plants yet';
        case 'scan_and_save': return 'Scan a plant to add it here';
        case 'confidence': return 'Confidence';
        case 'scanned_on': return 'Scanned on';
        case 'close': return 'Close';
        case 'delete': return 'Delete';
        case 'day_ago': return 'day ago';
        case 'days_ago': return 'days ago';
        case 'hour_ago': return 'hour ago';
        case 'hours_ago': return 'hours ago';
        case 'minute_ago': return 'minute ago';
        case 'minutes_ago': return 'minutes ago';
        case 'just_now': return 'Just now';
        case 'please_login': return 'Please login to see your saved plants';
        default: return key;
      }
    } else {
      switch (key) {
        case 'my_saved_plants': return 'میرے محفوظ پودے';
        case 'no_saved_plants': return 'ابھی تک کوئی پودا محفوظ نہیں';
        case 'scan_and_save': return 'پودے کو اسکین کریں اور اسے یہاں شامل کریں';
        case 'confidence': return 'اعتماد';
        case 'scanned_on': return 'اسکین کیا گیا';
        case 'close': return 'بند کریں';
        case 'delete': return 'حذف کریں';
        case 'day_ago': return 'دن پہلے';
        case 'days_ago': return 'دن پہلے';
        case 'hour_ago': return 'گھنٹہ پہلے';
        case 'hours_ago': return 'گھنٹے پہلے';
        case 'minute_ago': return 'منٹ پہلے';
        case 'minutes_ago': return 'منٹ پہلے';
        case 'just_now': return 'ابھی ابھی';
        case 'please_login': return 'اپنے محفوظ پودے دیکھنے کے لیے لاگ ان کریں';
        default: return key;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _setupRealTimeStream();
  }

  void _setupRealTimeStream() {
    _plantsStream = SavedPlantsService.getSavedPlantsStream();
    _plantsStream.listen((list) {
      setState(() {
        _diagnoses = list;
        _isLoading = false;
      });
    });
  }

  String _formatTime12Hour(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  String _formatDateTime12Hour(DateTime date) {
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';
    String at = isUrdu ? 'بجے' : 'at';
    return '${date.day}/${date.month}/${date.year} $at ${_formatTime12Hour(date)}';
  }

  String _timeAgo(DateTime date, bool isUrdu) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 0) {
      if (diff.inDays == 1) return '1 ${_translate('day_ago', isUrdu)}';
      return '${diff.inDays} ${_translate('days_ago', isUrdu)}';
    }
    if (diff.inHours > 0) {
      if (diff.inHours == 1) return '1 ${_translate('hour_ago', isUrdu)}';
      return '${diff.inHours} ${_translate('hours_ago', isUrdu)}';
    }
    if (diff.inMinutes > 0) {
      if (diff.inMinutes == 1) return '1 ${_translate('minute_ago', isUrdu)}';
      return '${diff.inMinutes} ${_translate('minutes_ago', isUrdu)}';
    }
    return _translate('just_now', isUrdu);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0F0A) : const Color(0xFFF0F9F0),
      appBar: AppBar(
        title: Text(_translate('my_saved_plants', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: user == null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 60, color: Colors.green[700]),
            const SizedBox(height: 24),
            Text(
              _translate('please_login', isUrdu),
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF0C5F2C)),
            ),
          ],
        ),
      )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diagnoses.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco_rounded, size: 60, color: Colors.green[700]),
            const SizedBox(height: 24),
            Text(
              _translate('no_saved_plants', isUrdu),
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF0C5F2C)),
            ),
            const SizedBox(height: 8),
            Text(
              _translate('scan_and_save', isUrdu),
              style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _diagnoses.length,
        itemBuilder: (context, index) {
          final d = _diagnoses[index];
          final docId = d['id']?.toString() ?? '';
          final plantName = d['plantName']?.toString() ?? 'Unknown';
          String condition = d['condition']?.toString() ?? 'Unknown';

          if (condition.toLowerCase() == 'healthy') {
            condition = 'Healthy';
          } else if (condition.toLowerCase() == 'unhealthy') {
            condition = 'Unhealthy';
          }

          final confidenceRaw = (d['confidence'] ?? 0.0).toDouble();
          final confidence = (confidenceRaw * 100).toStringAsFixed(1);

          final isHealthy = condition.toLowerCase() == 'healthy';

          final timestampStr = d['timestamp']?.toString() ?? DateTime.now().toIso8601String();
          final timestamp = DateTime.parse(timestampStr);

          final timeAgo = _timeAgo(timestamp, isUrdu);
          final fullDateTime = _formatDateTime12Hour(timestamp);

          final imagePath = d['imagePath']?.toString() ?? '';

          final cardColor = isDark
              ? (isHealthy ? const Color(0xFF1A2A1A) : const Color(0xFF3D1E00))
              : (isHealthy ? Colors.white : const Color(0xFFFFF3E0));

          final accentColor = isHealthy ? Colors.green : Colors.orange;
          final statusColor = isHealthy ? Colors.green : Colors.orange;

          return GestureDetector(
            onTap: () {
              PlantDetailsDialog.show(
                context,
                diagnosis: d,
                docId: docId,
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: accentColor.withOpacity(isDark ? 0.3 : 0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(isDark ? 0.2 : 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    PlantDetailsDialog.show(
                      context,
                      diagnosis: d,
                      docId: docId,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Plant Image
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [accentColor, accentColor.withOpacity(0.7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: (imagePath.isNotEmpty && File(imagePath).existsSync())
                                ? Image.file(
                              File(imagePath),
                              width: 65,
                              height: 65,
                              fit: BoxFit.cover,
                            )
                                : Center(
                              child: Icon(
                                isHealthy ? Icons.eco_rounded : Icons.healing_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Plant Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plantName,
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: statusColor.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      condition,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.analytics, size: 10, color: Colors.blue),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$confidence%',
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 12,
                                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    timeAgo,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 10,
                                    color: isDark ? Colors.grey[600] : Colors.grey[500],
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      fullDateTime,
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        color: isDark ? Colors.grey[500] : Colors.grey[500],
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Arrow Icon
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}