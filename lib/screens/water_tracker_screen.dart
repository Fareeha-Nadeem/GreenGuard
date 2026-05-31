import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../services/notification_service.dart';
import 'reminders_screen.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen> {
  List<Map<String, dynamic>> _plants = [];
  bool _isLoading = true;
  String? _selectedPlantName;

  // Default 10 plants with their watering intervals (in days)
  final List<Map<String, dynamic>> _defaultPlants = [
    {'name': '🌹 Rose', 'interval': 3, 'emoji': '🌹', 'color': Colors.red, 'waterNeeded': 'Moderate', 'lastWatered': null},
    {'name': '🍋 Lemon', 'interval': 5, 'emoji': '🍋', 'color': Colors.green, 'waterNeeded': 'Regular', 'lastWatered': null},
    {'name': '🌵 Aloe Vera', 'interval': 14, 'emoji': '🌵', 'color': Colors.teal, 'waterNeeded': 'Low', 'lastWatered': null},
    {'name': '🍅 Tomato', 'interval': 3, 'emoji': '🍅', 'color': Colors.red, 'waterNeeded': 'Frequent', 'lastWatered': null},
    {'name': '🥔 Potato', 'interval': 4, 'emoji': '🥔', 'color': Colors.brown, 'waterNeeded': 'Moderate', 'lastWatered': null},
    {'name': '💰 Money Plant', 'interval': 7, 'emoji': '💰', 'color': Colors.amber, 'waterNeeded': 'Low', 'lastWatered': null},
    {'name': '🌿 Tulsi', 'interval': 2, 'emoji': '🌿', 'color': Colors.lightGreen, 'waterNeeded': 'Regular', 'lastWatered': null},
    {'name': '🌸 Jasmine', 'interval': 4, 'emoji': '🌸', 'color': Colors.pink, 'waterNeeded': 'Moderate', 'lastWatered': null},
    {'name': '🌱 Mint', 'interval': 2, 'emoji': '🌱', 'color': Colors.lime, 'waterNeeded': 'Frequent', 'lastWatered': null},
    {'name': '🍎 Apple', 'interval': 5, 'emoji': '🍎', 'color': Colors.redAccent, 'waterNeeded': 'Regular', 'lastWatered': null},
  ];

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'water_tracker': return '💧 Water Tracker';
        case 'select_plant': return 'Select Plant';
        case 'last_watered': return 'Last Watered';
        case 'next_watering': return 'Next Watering Dates';
        case 'days': return 'days';
        case 'water_needs': return 'Water Needs';
        case 'set_reminder': return 'Set Reminder';
        case 'reminder_set': return '✅ Reminder set successfully!';
        case 'tap_to_set': return 'Tap to set last watered date';
        default: return key;
      }
    } else {
      switch (key) {
        case 'water_tracker': return '💧 پانی ٹریکر';
        case 'select_plant': return 'پودا منتخب کریں';
        case 'last_watered': return 'آخری پانی';
        case 'next_watering': return 'اگلی پانی کی تاریخیں';
        case 'days': return 'دن بعد';
        case 'water_needs': return 'پانی کی ضرورت';
        case 'set_reminder': return 'یاد دہانی سیٹ کریں';
        case 'reminder_set': return '✅ یاد دہانی سیٹ ہوگئی!';
        case 'tap_to_set': return 'تاریخ سیٹ کرنے کے لیے ٹیپ کریں';
        default: return key;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        final wateringSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('watering_schedules')
            .get();

        final Map<String, Map<String, dynamic>> savedData = {};
        for (var doc in wateringSnapshot.docs) {
          final data = doc.data();
          savedData[data['plantName']] = {
            'lastWatered': data['lastWatered'] != null ? (data['lastWatered'] as Timestamp).toDate() : null,
            'docId': doc.id,
          };
        }

        _plants = _defaultPlants.map((plant) {
          final saved = savedData[plant['name']];
          return {
            ...plant,
            'lastWatered': saved?['lastWatered'],
            'docId': saved?['docId'],
          };
        }).toList();
      } catch (e) {
        print('Error loading data: $e');
        _plants = List.from(_defaultPlants);
      }
    } else {
      _plants = List.from(_defaultPlants);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveLastWatered(String plantName, DateTime date) async {
    final user = FirebaseAuth.instance.currentUser;
    final plantIndex = _plants.indexWhere((p) => p['name'] == plantName);

    if (plantIndex != -1) {
      setState(() {
        _plants[plantIndex]['lastWatered'] = date;
      });
    }

    if (user != null) {
      final existingDoc = _plants[plantIndex]['docId'];

      if (existingDoc != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('watering_schedules')
            .doc(existingDoc)
            .update({
          'lastWatered': Timestamp.fromDate(date),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        final docRef = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('watering_schedules')
            .add({
          'plantName': plantName,
          'lastWatered': Timestamp.fromDate(date),
          'createdAt': FieldValue.serverTimestamp(),
        });

        setState(() {
          _plants[plantIndex]['docId'] = docRef.id;
        });
      }
    }
  }

  List<DateTime> _getNextWateringDates(DateTime lastWatered, int interval) {
    List<DateTime> dates = [];
    for (int i = 1; i <= 5; i++) {
      dates.add(lastWatered.add(Duration(days: interval * i)));
    }
    return dates;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime12Hour(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  String _getDayName(int dayNumber) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[dayNumber % 7];
  }

  Future<void> _selectLastWateredDate(BuildContext context, String plantName, int interval) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0C5F2C),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await _saveLastWatered(plantName, picked);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Last watered: ${_formatDate(picked)}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        setState(() {});
      }
    }
  }

  Future<void> _setReminder(String plantName, DateTime wateringDate, int interval, String emoji, Color color, String waterNeeded) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first'), backgroundColor: Colors.orange),
      );
      return;
    }

    final title = '💧 Water $plantName';
    final taskId = DateTime.now().millisecondsSinceEpoch.toString();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            SizedBox(width: 12),
            Text('Setting reminder...'),
          ],
        ),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );

    try {
      await NotificationService.scheduleTaskReminder(
        taskId: taskId,
        title: title,
        body: 'Time to water your $plantName!',
        scheduledTime: wateringDate,
        userEmail: user.email,
        plantName: plantName,
        emoji: emoji,
        reminderType: 'watering',
        waterNeeded: waterNeeded,
        condition: 'Regular watering schedule',
      );

      final reminderData = {
        'id': taskId,
        'title': title,
        'dateTime': Timestamp.fromDate(wateringDate),
        'createdAt': FieldValue.serverTimestamp(),
        'plantName': plantName,
        'interval': interval,
        'emoji': emoji,
        'waterNeeded': waterNeeded,
        'colorValue': color.value,
        'type': 'watering_reminder',
        'reminderTime': _formatTime12Hour(wateringDate),
        'isCompleted': false,
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('reminders')
          .add(reminderData);

      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '✅ Reminder set for $plantName on ${_formatDate(wateringDate)}',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            elevation: 10,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        );

        await Future.delayed(const Duration(milliseconds: 1500));


      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F9F0),
      appBar: AppBar(
        title: Text(
          _translate('water_tracker', isUrdu),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: const Color(0xFF0C5F2C),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C5F2C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.spa, color: Color(0xFF0C5F2C), size: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  _translate('select_plant', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0C5F2C),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Horizontal scrollable circle plants
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _plants.length,
                itemBuilder: (context, index) {
                  final plant = _plants[index];
                  final plantName = plant['name'];
                  final emoji = plant['emoji'];
                  final color = plant['color'] as Color;
                  final isSelected = _selectedPlantName == plantName;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedPlantName = plantName;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 12),
                      width: 80,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                          colors: [color, color.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                            : null,
                        color: isSelected ? null : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: isSelected ? color.withOpacity(0.4) : Colors.grey.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 32)),
                          const SizedBox(height: 4),
                          Text(
                            plantName.replaceFirst(emoji, '').trim(),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black87),
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // Selected Plant Details
            if (_selectedPlantName != null) ...[
              _buildSelectedPlantDetails(isUrdu),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedPlantDetails(bool isUrdu) {
    final plant = _plants.firstWhere((p) => p['name'] == _selectedPlantName);
    final plantName = plant['name'];
    final emoji = plant['emoji'];
    final color = plant['color'] as Color;
    final interval = plant['interval'];
    final waterNeeded = plant['waterNeeded'];
    final lastWatered = plant['lastWatered'] as DateTime?;

    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [color.withOpacity(0.25), color.withOpacity(0.1)]
                  : [color.withOpacity(0.15), color.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? color.withOpacity(0.5) : color.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              // Plant header
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                      ),
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 32)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plantName.replaceFirst(emoji, '').trim(),
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? color.withOpacity(0.2) : color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.water_drop, size: 12, color: Colors.blue),
                              const SizedBox(width: 4),
                              Text(
                                '${_translate('water_needs', isUrdu)}: $waterNeeded',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: isDark ? Colors.white70 : color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Last Watered Section
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.blue.withOpacity(0.15) : Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 20, color: Colors.blue),
                        const SizedBox(width: 10),
                        Text(
                          _translate('last_watered', isUrdu),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Last Watered Button
                    GestureDetector(
                      onTap: () => _selectLastWateredDate(context, plantName, interval),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.blue.withOpacity(0.2) : Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.history, size: 20, color: Colors.blue),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                lastWatered == null
                                    ? '📅 ${_translate('tap_to_set', isUrdu)}'
                                    : '${_formatDate(lastWatered)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: lastWatered == null
                                      ? (isDark ? Colors.grey[400] : Colors.grey)
                                      : (isDark ? Colors.white : Colors.blue),
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.blue),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Next Watering Dates
                    if (lastWatered != null) ...[
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 20, color: Colors.green),
                          const SizedBox(width: 10),
                          Text(
                            _translate('next_watering', isUrdu),
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._getNextWateringDates(lastWatered, interval).asMap().entries.map((entry) {
                        final date = entry.value;
                        final index = entry.key;
                        final dayNumber = date.day;
                        final dayName = _getDayName(date.weekday);
                        final daysAfter = interval * (index + 1);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [color.withOpacity(0.2), Colors.grey]
                                  : [color.withOpacity(0.1), Colors.white],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color.withOpacity(0.2)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Date Box
                              Container(
                                width: 40,
                                height: 45,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [color, color.withOpacity(0.7)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '$dayNumber',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        dayName,
                                        style: const TextStyle(
                                          fontSize: 8,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Date info
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatDate(date),
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const SizedBox(width: 4),
                                        Text(
                                          '$daysAfter ${_translate('days', isUrdu)} after last watering',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: isDark ? Colors.white70 : Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Set Reminder Button
                              SizedBox(
                                width: 70,
                                child: ElevatedButton.icon(
                                  onPressed: () => _setReminder(
                                    plantName.replaceFirst(emoji, '').trim(),
                                    date,
                                    interval,
                                    emoji,
                                    color,
                                    waterNeeded,
                                  ),
                                  label: Text(
                                    _translate('set_reminder', isUrdu),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ] else ...[
                      // Show message when no last watered date
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.orange.withOpacity(0.15) : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.orange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '📌 ${_translate('tap_to_set', isUrdu)} to see next watering dates',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}