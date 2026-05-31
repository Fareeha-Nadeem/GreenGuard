import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import 'reminders_screen.dart';

class CareSuggestionsScreen extends StatefulWidget {
  final String plantName;
  final String condition;
  final File? imageFile;
  final Map<String, dynamic>? plantData;
  final String? plantDocId;

  const CareSuggestionsScreen({
    super.key,
    required this.plantName,
    required this.condition,
    this.imageFile,
    this.plantData,
    this.plantDocId,
  });

  @override
  State<CareSuggestionsScreen> createState() => _CareSuggestionsScreenState();
}

class _CareSuggestionsScreenState extends State<CareSuggestionsScreen> {
  bool _isSettingReminder = false;
  late Map<String, dynamic> _geminiData;

  @override
  void initState() {
    super.initState();
    _loadGeminiData();
  }

  void _loadGeminiData() {
    // Only use Gemini data
    _geminiData = {
      'diseaseName': widget.plantData?['diseaseName'] ?? widget.condition,
      'cause': widget.plantData?['cause'] ?? 'Unknown',
      'treatment': widget.plantData?['treatment'] ?? 'No treatment available',
      'watering': widget.plantData?['watering'] ?? 'Water when soil feels dry',
      'fertilizer': widget.plantData?['fertilizer'] ?? 'Monthly balanced fertilizer',
      'sunlight': widget.plantData?['sunlight'] ?? '6-8 hours indirect sunlight',
    };
  }

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'care_suggestions': return 'Care Suggestions';
        case 'watering': return '💧 Watering';
        case 'fertilizer': return '🌱 Fertilizer';
        case 'light': return '☀️ Light';
        case 'health_tip': return '🩺 Health Tip';
        case 'back_to_diagnosis': return 'Back to Diagnosis';
        case 'set_reminder': return '⏰ Set Reminder';
        case 'recovery_time': return '⏱️ Recovery Time';
        case 'expected_recovery': return 'Expected Recovery';
        case 'severity': return 'Severity';
        case 'immediate_actions': return 'Immediate Actions';
        case 'reminder_time': return 'Select Reminder Time';
        case 'reminder_set': return 'Reminder set successfully!';
        case 'close': return 'Close';
        case 'cancel': return 'Cancel';
        case 'set': return 'Set';
        case 'reminder_title': return 'Care Reminder';
        case 'disease': return '🦠 Disease';
        case 'cause': return '🔬 Cause';
        case 'treatment': return '🩺 Treatment';
        case 'temperature': return '🌡️ Temperature';
        default: return key;
      }
    } else {
      switch (key) {
        case 'care_suggestions': return 'دیکھ بھال کی تجاویز';
        case 'watering': return '💧 پانی دینا';
        case 'fertilizer': return '🌱 کھاد ڈالنا';
        case 'light': return '☀️ روشنی';
        case 'health_tip': return '🩺 صحت کی تجویز';
        case 'back_to_diagnosis': return 'تشخیص پر واپس جائیں';
        case 'set_reminder': return '⏰ یاد دہانی مقرر کریں';
        case 'recovery_time': return '⏱️ صحت یابی کا وقت';
        case 'expected_recovery': return 'متوقع صحت یابی';
        case 'severity': return 'شدت';
        case 'immediate_actions': return 'فوری اقدامات';
        case 'reminder_time': return 'یاد دہانی کا وقت منتخب کریں';
        case 'reminder_set': return 'یاد دہانی کامیابی سے مقرر ہوگئی!';
        case 'close': return 'بند کریں';
        case 'cancel': return 'منسوخ کریں';
        case 'set': return 'مقرر کریں';
        case 'reminder_title': return 'دیکھ بھال کی یاد دہانی';
        case 'disease': return '🦠 بیماری';
        case 'cause': return '🔬 وجہ';
        case 'treatment': return '🩺 علاج';
        case 'temperature': return '🌡️ درجہ حرارت';
        default: return key;
      }
    }
  }

  bool get isHealthy => widget.condition.toLowerCase().contains('healthy');
  bool get isGemini => true;

  String _formatTime12Hour(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _setReminder() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first'), backgroundColor: Colors.orange),
      );
      return;
    }

    DateTime selectedDateTime = DateTime.now().add(const Duration(minutes: 2));
    String selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}';

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.alarm_add, color: Colors.orange),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _translate('reminder_time', isUrdu),
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Text('📅 Selected Time', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green)),
                        const SizedBox(height: 4),
                        Text(selectedTimeDisplay, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today, color: Color(0xFF0C5F2C)),
                      title: Text('${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year}', style: GoogleFonts.poppins(color: isDark ? Colors.white : Colors.black87)),
                      subtitle: Text(_formatTime12Hour(selectedDateTime), style: GoogleFonts.poppins(color: isDark ? Colors.grey[400] : Colors.grey[600])),
                      trailing: const Icon(Icons.edit, color: Color(0xFF0C5F2C)),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: selectedDateTime,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (pickedDate != null) {
                          final pickedTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                          );
                          if (pickedTime != null) {
                            setDialogState(() {
                              selectedDateTime = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
                              selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}';
                            });
                          }
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('⚡ Quick Options', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[500])),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildQuickOption('2 min', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(minutes: 2)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('5 min', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(minutes: 5)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('15 min', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(minutes: 15)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('30 min', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(minutes: 30)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('1 hour', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(hours: 1)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('2 hours', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(hours: 2)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('1 day', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(days: 1)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('2 days', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(days: 2)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                      _buildQuickOption('1 week', () { setDialogState(() { selectedDateTime = DateTime.now().add(const Duration(days: 7)); selectedTimeDisplay = '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${_formatTime12Hour(selectedDateTime)}'; }); }, isDark),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(_translate('cancel', isUrdu), style: GoogleFonts.poppins(color: isDark ? Colors.white70 : Colors.grey[600]))),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(children: [SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)), SizedBox(width: 12), Text('Setting reminder...')]),
                      backgroundColor: Colors.orange,
                      behavior: SnackBarBehavior.floating,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  try {
                    final taskId = DateTime.now().millisecondsSinceEpoch.toString();
                    final emoji = widget.plantName.contains('Rose') ? '🌹' : widget.plantName.contains('Mint') ? '🌱' : widget.plantName.contains('Aloe') ? '🌵' : '🌿';
                    final reminderData = {
                      'id': taskId,
                      'title': '🌿 ${widget.plantName} Care Reminder',
                      'dateTime': Timestamp.fromDate(selectedDateTime),
                      'createdAt': FieldValue.serverTimestamp(),
                      'plantName': widget.plantName,
                      'condition': widget.condition,
                      'type': 'care',
                      'emoji': emoji,
                      'reminderTime': _formatTime12Hour(selectedDateTime),
                      'isCompleted': false,
                    };
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('reminders')
                        .doc(taskId)
                        .set(reminderData);
                    await NotificationService.scheduleTaskReminder(
                      taskId: taskId,
                      title: '🌿 ${widget.plantName} Care Reminder',
                      body: 'Time to check on your ${widget.plantName}! Follow the care suggestions.',
                      scheduledTime: selectedDateTime,
                      userEmail: user.email,
                      plantName: widget.plantName,
                      emoji: emoji,
                      reminderType: 'care',
                      waterNeeded: 'Follow care suggestions',
                      condition: widget.condition,
                    );
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(children: [
                          Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.check, size: 16, color: Colors.white)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(_translate('reminder_set', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w500))),
                        ]),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        elevation: 10,
                        duration: const Duration(seconds: 3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    );
                    await Future.delayed(const Duration(milliseconds: 2000));
                    if (mounted) {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const RemindersScreen()));
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0C5F2C), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: Text(_translate('set', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickOption(String label, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [const Color(0xFF0C5F2C), const Color(0xFF4CAF50)]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F9F5),
      appBar: AppBar(
        title: Text(_translate('care_suggestions', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: _isSettingReminder
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plant Image
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Colors.purple.shade300, Colors.purple.shade700]),
                  boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.4), blurRadius: 20, spreadRadius: 5)],
                ),
                child: ClipOval(
                  child: widget.imageFile != null
                      ? Image.file(widget.imageFile!, fit: BoxFit.cover, width: 120, height: 120)
                      : widget.plantData?['imagePath'] != null && (widget.plantData!['imagePath'] as String).isNotEmpty
                      ? Image.file(File(widget.plantData!['imagePath']), fit: BoxFit.cover, width: 120, height: 120)
                      : Container(color: Colors.white.withOpacity(0.2), child: Icon(Icons.auto_awesome, size: 50, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Plant Name & Condition
            Center(
              child: Column(
                children: [
                  Text(widget.plantName, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(color: Colors.purple.withOpacity(0.2), borderRadius: BorderRadius.circular(30)),
                        child: Text(widget.condition, style: GoogleFonts.poppins(fontSize: 16, color: Colors.purple)),
                      ),

                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // GEMINI DETAILED SECTION
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark ? [Colors.deepPurple.shade900.withOpacity(0.3), Colors.purple.shade900.withOpacity(0.3)] : [Colors.purple.shade50, Colors.deepPurple.shade50],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.purple.withOpacity(0.3)),
                boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.purple, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI-Powered Diagnosis',
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purple),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Disease Name
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.red.shade900.withOpacity(0.2) : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.bug_report, color: Colors.red.shade700, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _translate('disease', isUrdu),
                                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red.shade700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _geminiData['diseaseName'],
                                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red.shade800),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cause
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.orange.shade900.withOpacity(0.2) : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.science, color: Colors.orange.shade700, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _translate('cause', isUrdu),
                                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.orange.shade700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _geminiData['cause'],
                                style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Treatment
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.blue.shade900.withOpacity(0.2) : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.medical_services, color: Colors.blue.shade700, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              _translate('treatment', isUrdu),
                              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _geminiData['treatment'],
                          style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white70 : Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Watering, Fertilizer, Sunlight
                  _buildGeminiDetailTile(
                    icon: Icons.water_drop,
                    title: _translate('watering', isUrdu),
                    value: _geminiData['watering'],
                    color: Colors.blue,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildGeminiDetailTile(
                    icon: Icons.grass,
                    title: _translate('fertilizer', isUrdu),
                    value: _geminiData['fertilizer'],
                    color: Colors.brown,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildGeminiDetailTile(
                    icon: Icons.lightbulb,
                    title: _translate('light', isUrdu),
                    value: _geminiData['sunlight'],
                    color: Colors.amber,
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _setReminder,
                icon: const Icon(Icons.alarm, color: Colors.white),
                label: Text(_translate('set_reminder', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              label: Text(_translate('back_to_diagnosis', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C5F2C),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildGeminiDetailTile({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? color.withOpacity(0.15) : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: color)),
                const SizedBox(height: 2),
                Text(value, style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}