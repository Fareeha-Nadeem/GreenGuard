import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/navigation/bottom_nav_bar.dart';
import 'home_screen.dart';
import '../widgets/scan/scan_page.dart';
import 'profile_screen.dart';
import 'ai_chatbot_screen.dart';
import '../providers/profile_provider.dart';
import '../services/blockchain_service.dart';

class DatabaseManagementScreen extends StatefulWidget {
  const DatabaseManagementScreen({super.key});

  @override
  State<DatabaseManagementScreen> createState() => _DatabaseManagementScreenState();
}

class _DatabaseManagementScreenState extends State<DatabaseManagementScreen> {
  String _selectedTab = 'overview';
  bool _isLoading = false;
  Map<String, dynamic> _userStats = {};
  List<Map<String, dynamic>> _savedPlants = [];
  List<Map<String, dynamic>> _remindersHistory = [];
  String _userName = '';
  String _userPhotoUrl = '';
  String _userEmail = '';

  final Color _primaryGreen = const Color(0xFF0C5F2C);
  final Color _lightGreen = const Color(0xFF4CAF50);
  final Color _warmOrange = const Color(0xFFFF9800);
  final Color _softBlue = const Color(0xFF2196F3);
  final Color _purpleAccent = const Color(0xFF9C27B0);

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'database_management': return 'My Garden';
        case 'user_data_analytics': return 'Your Plant Journey';
        case 'complete_history': return 'Complete History';
        case 'overview': return 'Overview';
        case 'diagnoses': return 'Diagnoses';
        case 'saved_plants': return 'My Plants';
        case 'reminders': return 'Reminders';
        case 'total_diagnoses': return 'Plants Scanned';
        case 'total_saved_plants': return 'Saved Plants';
        case 'total_reminders': return 'Reminders';
        case 'member_since': return 'Member Since';
        case 'last_active': return 'Last Active';
        case 'plant_name': return 'Plant';
        case 'condition': return 'Condition';
        case 'confidence': return 'Confidence';
        case 'date': return 'Date';
        case 'time': return 'Time';
        case 'title': return 'Title';
        case 'export_data': return 'Export Data';
        case 'refresh': return 'Refresh';
        case 'no_data': return 'No data found';
        case 'loading': return 'Loading...';
        case 'please_login': return 'Please login to view your data';
        case 'export_title': return 'Export Your Data';
        case 'export_message': return 'Your data has been exported to a text file.';
        case 'close': return 'Close';
        case 'share': return 'Share';
        case 'export_error': return 'Error exporting data';
        case 'healthy': return 'Healthy';
        case 'attention': return 'Attention';
        case 'days_ago': return 'days ago';
        case 'today': return 'Today';
        case 'yesterday': return 'Yesterday';
        case 'view_details': return 'View Details';
        case 'plant_details': return 'Plant Details';
        case 'saved_on': return 'Saved on';
        case 'status': return 'Status';
        case 'completed': return 'Completed';
        case 'pending': return 'Pending';
        case 'deleted': return 'Deleted';
        case 'reminder_history': return 'Reminder History';
        case 'your_plants': return 'Your Plants';
        case 'scan_history': return 'Scan History';
        default: return key;
      }
    } else {
      switch (key) {
        case 'database_management': return 'میرا باغ';
        case 'user_data_analytics': return 'آپ کے پودوں کا سفر';
        case 'complete_history': return 'مکمل تاریخچہ';
        case 'overview': return 'جائزہ';
        case 'diagnoses': return 'تشخیصات';
        case 'saved_plants': return 'میرے پودے';
        case 'reminders': return 'یاد دہانیاں';
        case 'total_diagnoses': return 'اسکین کیے گئے پودے';
        case 'total_saved_plants': return 'محفوظ پودے';
        case 'total_reminders': return 'یاد دہانیاں';
        case 'member_since': return 'رکنیت از';
        case 'last_active': return 'آخری سرگرمی';
        case 'plant_name': return 'پودا';
        case 'condition': return 'حالت';
        case 'confidence': return 'اعتماد';
        case 'date': return 'تاریخ';
        case 'time': return 'وقت';
        case 'title': return 'عنوان';
        case 'export_data': return 'ڈیٹا برآمد کریں';
        case 'refresh': return 'ریفریش';
        case 'no_data': return 'کوئی ڈیٹا نہیں';
        case 'loading': return 'لوڈ ہو رہا ہے...';
        case 'please_login': return 'ڈیٹا دیکھنے کے لیے لاگ ان کریں';
        case 'export_title': return 'اپنا ڈیٹا برآمد کریں';
        case 'export_message': return 'آپ کا ڈیٹا ٹیکسٹ فائل میں محفوظ ہوگیا۔';
        case 'close': return 'بند کریں';
        case 'share': return 'شیئر کریں';
        case 'export_error': return 'ڈیٹا برآمد کرنے میں خرابی';
        case 'healthy': return 'صحت مند';
        case 'attention': return 'توجہ درکار';
        case 'days_ago': return 'دن پہلے';
        case 'today': return 'آج';
        case 'yesterday': return 'کل';
        case 'view_details': return 'تفصیلات دیکھیں';
        case 'plant_details': return 'پودے کی تفصیلات';
        case 'saved_on': return 'محفوظ کردہ';
        case 'status': return 'حیثیت';
        case 'completed': return 'مکمل';
        case 'pending': return 'زیر التواء';
        case 'deleted': return 'حذف شدہ';
        case 'reminder_history': return 'یاد دہانیوں کی تاریخ';
        case 'your_plants': return 'آپ کے پودے';
        case 'scan_history': return 'اسکین کی تاریخ';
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
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';
    String ampm = period == 'AM' ? (isUrdu ? 'صبح' : 'AM') : (isUrdu ? 'شام' : 'PM');
    return '$hour12:${minute.toString().padLeft(2, '0')} $ampm';
  }

  // Format date and time in 12-hour format
  String _formatDateTime(DateTime date) {
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';
    String at = isUrdu ? 'بجے' : 'at';
    return '${date.day}/${date.month}/${date.year} $at ${_formatTime12Hour(date)}';
  }

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await _loadUserData();
    await _loadUserStats();
    await _loadSavedPlants();
    await _loadRemindersHistory();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);

    setState(() {
      _userName = profileProvider.getUserName();
      _userEmail = profileProvider.getUserEmail();
      _userPhotoUrl = profileProvider.profileImageUrl ?? '';
    });
  }

  Future<void> _loadUserStats() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final diagnoses = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('diagnoses')
          .get();

      final savedPlants = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('saved_plants')
          .get();

      final reminders = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('reminders')
          .get();

      setState(() {
        _userStats = {
          'diagnosesCount': diagnoses.docs.length,
          'savedPlantsCount': savedPlants.docs.length,
          'remindersCount': reminders.docs.length,
          'memberSince': user.metadata.creationTime,
          'lastSignIn': user.metadata.lastSignInTime,
        };
      });
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  Future<void> _loadSavedPlants() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('saved_plants')
          .orderBy('savedAt', descending: true)
          .get();

      setState(() {
        _savedPlants = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'plantName': data['plantName'] ?? 'Unknown',
            'savedAt': _getTimestamp(data['savedAt']),
            'condition': data['condition'] ?? '-',
            'confidence': data['confidence'] ?? 0,
          };
        }).toList();
      });
    } catch (e) {
      print('Error loading saved plants: $e');
    }
  }

  Future<void> _loadRemindersHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final remindersSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('reminders')
          .orderBy('dateTime', descending: true)
          .get();

      final tasksSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .orderBy('date', descending: true)
          .get();

      List<Map<String, dynamic>> allReminders = [];

      for (var doc in remindersSnapshot.docs) {
        final data = doc.data();
        final dateTime = _getTimestamp(data['dateTime']);
        final isCompleted = data['isCompleted'] == true;
        final isDeleted = data['isDeleted'] == true;

        String status = 'pending';
        if (isDeleted) status = 'deleted';
        else if (isCompleted) status = 'completed';

        allReminders.add({
          'id': doc.id,
          'title': data['title'] ?? 'Unknown',
          'plantName': data['plantName'] ?? 'Not specified',
          'dateTime': dateTime,
          'status': status,
          'type': 'reminder',
          'createdAt': _getTimestamp(data['createdAt']),
          'deletedAt': _getTimestamp(data['deletedAt']),
          'completedAt': _getTimestamp(data['completedAt']),
        });
      }

      for (var doc in tasksSnapshot.docs) {
        final data = doc.data();
        final taskDate = _getTimestamp(data['date']);
        final timeStr = data['time'] ?? '12:00';

        DateTime? dateTime;
        if (taskDate != null) {
          dateTime = _parseTimeToDateTime(taskDate, timeStr);
        }

        final isCompleted = data['isCompleted'] == true;
        final isDeleted = data['isDeleted'] == true;

        String status = 'pending';
        if (isDeleted) status = 'deleted';
        else if (isCompleted) status = 'completed';

        allReminders.add({
          'id': doc.id,
          'title': data['title'] ?? 'Task',
          'plantName': data['plantName'] ?? 'Not specified',
          'dateTime': dateTime,
          'status': status,
          'type': 'task',
          'createdAt': _getTimestamp(data['createdAt']),
          'deletedAt': _getTimestamp(data['deletedAt']),
          'completedAt': _getTimestamp(data['completedAt']),
        });
      }

      allReminders.sort((a, b) {
        final aTime = a['dateTime'] ?? DateTime(2000);
        final bTime = b['dateTime'] ?? DateTime(2000);
        return bTime.compareTo(aTime);
      });

      setState(() {
        _remindersHistory = allReminders;
        _userStats['remindersCount'] = _remindersHistory.where((r) => r['status'] != 'deleted').length;
      });
    } catch (e) {
      print('Error loading reminders history: $e');
    }
  }

  DateTime? _parseTimeToDateTime(DateTime date, String timeStr) {
    try {
      int hour = 0, minute = 0;
      if (timeStr.contains('AM') || timeStr.contains('PM')) {
        final parts = timeStr.split(' ');
        final timeParts = parts[0].split(':');
        hour = int.parse(timeParts[0]);
        minute = int.parse(timeParts[1]);
        if (parts[1] == 'PM' && hour != 12) hour += 12;
        if (parts[1] == 'AM' && hour == 12) hour = 0;
      } else {
        final timeParts = timeStr.split(':');
        hour = int.parse(timeParts[0]);
        minute = int.parse(timeParts[1]);
      }
      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      return date;
    }
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'completed': return '✅';
      case 'deleted': return '🗑️';
      default: return '⏳';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed': return Colors.green;
      case 'deleted': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getDaysAgo(DateTime date) {
    final difference = DateTime.now().difference(date).inDays;
    final isUrdu = Provider.of<LocaleProvider>(context, listen: false).locale.languageCode == 'ur';
    if (difference == 0) return isUrdu ? 'آج' : 'Today';
    if (difference == 1) return isUrdu ? 'کل' : 'Yesterday';
    return isUrdu ? '$difference دن پہلے' : '$difference days ago';
  }

  DateTime? _getTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  void _showReminderDetails(Map<String, dynamic> data, bool isDark, bool isUrdu) {
    final dateTime = data['dateTime'] as DateTime?;
    final status = data['status'];
    final statusText = _translate(status, isUrdu);
    final statusIcon = _getStatusIcon(status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(statusIcon, style: const TextStyle(fontSize: 30)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] ?? 'Unknown',
                        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$statusText ${data['type'] == 'task' ? (isUrdu ? 'کام' : 'Task') : (isUrdu ? 'یاد دہانی' : 'Reminder')}',
                          style: GoogleFonts.poppins(fontSize: 12, color: _getStatusColor(status)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailRow(isUrdu ? 'پودا' : 'Plant', data['plantName'] ?? (isUrdu ? 'مخصوص نہیں' : 'Not specified'), Icons.local_florist, isDark),
            if (dateTime != null) ...[
              _buildDetailRow(isUrdu ? 'تاریخ اور وقت' : 'Date & Time', _formatDateTime(dateTime), Icons.calendar_today, isDark),
              _buildDetailRow(isUrdu ? 'کب' : 'When', _getDaysAgo(dateTime), Icons.access_time, isDark),
            ],
            if (data['completedAt'] != null)
              _buildDetailRow(isUrdu ? 'مکمل کیا' : 'Completed on', _formatDateTime(data['completedAt']), Icons.check_circle, isDark),
            if (data['deletedAt'] != null)
              _buildDetailRow(isUrdu ? 'حذف کیا' : 'Deleted on', _formatDateTime(data['deletedAt']), Icons.delete, isDark),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _translate('close', isUrdu),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _primaryGreen),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final user = FirebaseAuth.instance.currentUser;
    final profileProvider = Provider.of<ProfileProvider>(context);

    if (user == null) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        appBar: AppBar(
          title: Text(_translate('database_management', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          backgroundColor: _primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(child: Text(_translate('please_login', isUrdu))),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F9F5),
      appBar: AppBar(
        title: Text(_translate('database_management', isUrdu), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
            tooltip: _translate('refresh', isUrdu),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Cards
          Container(
            padding: const EdgeInsets.all(16),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Row(
              children: [
                _buildStatCard(
                  title: _translate('total_diagnoses', isUrdu),
                  value: _userStats['diagnosesCount'] ?? 0,
                  icon: Icons.spa,
                  color: Colors.green,
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  title: _translate('total_saved_plants', isUrdu),
                  value: _userStats['savedPlantsCount'] ?? 0,
                  icon: Icons.save,
                  color: Colors.blue,
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  title: _translate('total_reminders', isUrdu),
                  value: _userStats['remindersCount'] ?? 0,
                  icon: Icons.notifications_active,
                  color: Colors.orange,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          // User Info Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1A2A1A), const Color(0xFF1E1E1E)]
                    : [const Color(0xFF0C5F2C).withOpacity(0.15), const Color(0xFF4CAF50).withOpacity(0.15)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.grey[800]! : const Color(0xFF0C5F2C).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [_primaryGreen, _lightGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _primaryGreen.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: profileProvider.getProfileImageProvider() != null
                        ? Image(
                      image: profileProvider.getProfileImageProvider()!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: _primaryGreen,
                          child: const Icon(Icons.person, color: Colors.white, size: 30),
                        );
                      },
                    )
                        : Container(
                      color: _primaryGreen,
                      child: const Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profileProvider.getUserName(),
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : _primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profileProvider.getUserEmail(),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        children: [
                          _buildUserInfoBadge(
                            label: _translate('member_since', isUrdu),
                            value: _formatDate(_userStats['memberSince']),
                            icon: Icons.calendar_today,
                            color: _primaryGreen,
                            isDark: isDark,
                          ),
                          _buildUserInfoBadge(
                            label: _translate('last_active', isUrdu),
                            value: _formatDate(_userStats['lastSignIn']),
                            icon: Icons.access_time,
                            color: _warmOrange,
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildTabButton('overview', Icons.dashboard, _translate('overview', isUrdu), isDark, _primaryGreen),
                _buildTabButton('diagnoses', Icons.spa, _translate('diagnoses', isUrdu), isDark, Colors.green),
                _buildTabButton('saved_plants', Icons.save, _translate('saved_plants', isUrdu), isDark, Colors.blue),
                _buildTabButton('reminders', Icons.notifications, _translate('reminders', isUrdu), isDark, Colors.orange),
                _buildTabButton('blockchain', Icons.link, 'Blockchain', isDark, Colors.purple),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: _buildTabContent(user.uid, isDark, isUrdu),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
          } else if (index == 1) {

          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AiChatbotScreen()));
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          }
        },
      ),
    );
  }

  Widget _buildUserInfoBadge({required String label, required String value, required IconData icon, required Color color, required bool isDark}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          '$label: $value',
          style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.grey[400] : Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildStatCard({required String title, required int value, required IconData icon, required Color color, required bool isDark}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [color.withOpacity(0.2), const Color(0xFF1E1E1E)]
                : [color.withOpacity(0.15), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              value.toString(),
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              title,
              style: GoogleFonts.poppins(fontSize: 10, color: isDark ? Colors.grey[400] : Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String tab, IconData icon, String label, bool isDark, Color color) {
    final isSelected = _selectedTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = tab),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            gradient: isSelected
                ? LinearGradient(
              colors: [color, color.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : null,
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600])),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(fontSize: 10, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal, color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600])),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildTabContent(String userId, bool isDark, bool isUrdu) {
    switch (_selectedTab) {
      case 'diagnoses':
        return _buildDiagnosesList(userId, isDark, isUrdu);
      case 'saved_plants':
        return _buildSavedPlantsList(isDark, isUrdu);
      case 'reminders':
        return _buildRemindersList(isDark, isUrdu);
      case 'blockchain':
        return _buildBlockchainContent(isDark, isUrdu);
      default:
        return _buildOverviewContent(userId, isDark, isUrdu);
    }
  }

  Widget _buildOverviewContent(String userId, bool isDark, bool isUrdu) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1A2A1A), const Color(0xFF1E1E1E)]
                    : [Colors.green.shade50, Colors.green.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? Colors.grey[800]! : Colors.green.shade200,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black.withOpacity(0.3) : Colors.green.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(Icons.eco, size: 50, color: isDark ? Colors.green.shade300 : const Color(0xFF0C5F2C)),
                const SizedBox(height: 12),
                Text(
                  _translate('user_data_analytics', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                  ),
                ),
                const SizedBox(height: 16),
                _buildOverviewRow(_translate('total_diagnoses', isUrdu), _userStats['diagnosesCount'] ?? 0, Icons.spa, Colors.green, isDark),
                const SizedBox(height: 8),
                _buildOverviewRow(_translate('total_saved_plants', isUrdu), _userStats['savedPlantsCount'] ?? 0, Icons.save, Colors.blue, isDark),
                const SizedBox(height: 8),
                _buildOverviewRow(_translate('total_reminders', isUrdu), _remindersHistory.length, Icons.notifications, Colors.orange, isDark),
                const SizedBox(height: 16),
                _buildOverviewRow(_translate('completed', isUrdu), _remindersHistory.where((r) => r['status'] == 'completed').length, Icons.check_circle, Colors.green, isDark),
                const SizedBox(height: 8),
                _buildOverviewRow(_translate('pending', isUrdu), _remindersHistory.where((r) => r['status'] == 'pending').length, Icons.pending, Colors.orange, isDark),
                const SizedBox(height: 16),
                Text(
                  '${_translate('member_since', isUrdu)}: ${_formatDate(_userStats['memberSince'])}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Colors.grey[800]! : Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Text(
                  _translate('complete_history', isUrdu),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(Icons.tap_and_play, color: isDark ? Colors.grey[600] : Colors.grey),
                Text(
                  isUrdu ? 'تفصیلی تاریخ دیکھنے کے لیے دوسرے ٹیبز پر تھپتھپائیں' : 'Tap on other tabs to see detailed history',
                  style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[500] : Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewRow(String label, int value, IconData icon, Color color, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
          ],
        ),
        Text(
          value.toString(),
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildDiagnosesList(String userId, bool isDark, bool isUrdu) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('diagnoses')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.spa, size: 60, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(_translate('no_data', isUrdu), style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey)),
              ],
            ),
          );
        }
        final docs = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final timestamp = _getTimestamp(data['timestamp']);
            final plantName = data['plantName'] ?? 'Unknown';
            final condition = data['condition'] ?? 'Unknown';
            final confidence = (data['confidence'] ?? 0) * 100;
            final isHealthy = condition.toLowerCase().contains('healthy');
            return GestureDetector(
              onTap: () => _showReminderDetails({
                'title': plantName,
                'plantName': plantName,
                'dateTime': timestamp,
                'status': 'pending',
                'type': 'diagnosis',
              }, isDark, isUrdu),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? (isHealthy
                        ? [const Color(0xFF1A2A1A), const Color(0xFF1E1E1E)]
                        : [const Color(0xFF2A1A1A), const Color(0xFF1E1E1E)])
                        : (isHealthy
                        ? [Colors.green.shade50, Colors.green.shade100]
                        : [Colors.orange.shade50, Colors.orange.shade100]),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? (isHealthy ? Colors.green.shade900 : Colors.orange.shade900)
                        : (isHealthy ? Colors.green.shade200 : Colors.orange.shade200),
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isHealthy ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(isHealthy ? Icons.eco : Icons.healing, color: Colors.white, size: 24),
                  ),
                  title: Text(
                    plantName,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$condition (${confidence.toStringAsFixed(1)}%)',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      if (timestamp != null)
                        Text(
                          _getDaysAgo(timestamp),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: isDark ? Colors.grey[500] : Colors.grey,
                          ),
                        ),
                    ],
                  ),
                  trailing: Icon(Icons.chevron_right, color: isDark ? Colors.grey[600] : Colors.grey),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSavedPlantsList(bool isDark, bool isUrdu) {
    if (_savedPlants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.save, size: 80, color: isDark ? Colors.blue.shade400 : Colors.blue.shade300),
            const SizedBox(height: 16),
            Text(
              _translate('no_data', isUrdu),
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: isDark ? Colors.grey[400] : Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              isUrdu ? 'پودے اسکین کریں اور محفوظ کریں' : 'Scan and save plants to see them here',
              style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[500] : Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _savedPlants.length,
      itemBuilder: (context, index) {
        final plant = _savedPlants[index];
        return GestureDetector(
          onTap: () => _showReminderDetails({
            'title': plant['plantName'],
            'plantName': plant['plantName'],
            'dateTime': plant['savedAt'],
            'status': 'completed',
            'savedOn': plant['savedAt'],
          }, isDark, isUrdu),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1A2A3A), const Color(0xFF1E1E1E)]
                    : [Colors.blue.shade50, Colors.blue.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.blue.shade900 : Colors.blue.shade200,
              ),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.save, color: Colors.white, size: 22),
              ),
              title: Text(
                plant['plantName'] ?? (isUrdu ? 'نامعلوم' : 'Unknown'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Text(
                plant['savedAt'] != null
                    ? '${isUrdu ? 'محفوظ کردہ' : 'Saved'}: ${_getDaysAgo(plant['savedAt'])}'
                    : (isUrdu ? 'تاریخ نامعلوم' : 'Date unknown'),
                style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey),
              ),
              trailing: Icon(Icons.chevron_right, color: isDark ? Colors.grey[600] : Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRemindersList(bool isDark, bool isUrdu) {
    if (_remindersHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 80, color: isDark ? Colors.orange.shade400 : Colors.orange.shade300),
            const SizedBox(height: 16),
            Text(_translate('no_data', isUrdu), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: isDark ? Colors.grey[400] : Colors.grey)),
            const SizedBox(height: 8),
            Text(
              isUrdu ? 'ابھی تک کوئی یاد دہانی شامل نہیں' : 'No reminders added yet',
              style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey[500] : Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _remindersHistory.length,
      itemBuilder: (context, index) {
        final reminder = _remindersHistory[index];
        final status = reminder['status'];
        final statusIcon = _getStatusIcon(status);
        final statusColor = _getStatusColor(status);
        final statusText = _translate(status, isUrdu);
        final dateTime = reminder['dateTime'] as DateTime?;

        return GestureDetector(
          onTap: () => _showReminderDetails(reminder, isDark, isUrdu),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [statusColor.withOpacity(0.15), const Color(0xFF1E1E1E)]
                    : [statusColor.withOpacity(0.1), statusColor.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: statusColor.withOpacity(0.3)),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(statusIcon, style: const TextStyle(fontSize: 18)),
              ),
              title: Text(
                reminder['title'] ?? (isUrdu ? 'نامعلوم' : 'Unknown'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${reminder['plantName']} • ${reminder['type'] == 'task' ? (isUrdu ? 'کام' : 'Task') : (isUrdu ? 'یاد دہانی' : 'Reminder')}',
                    style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey),
                  ),
                  if (dateTime != null)
                    Text(
                      _formatDateTime(dateTime),
                      style: GoogleFonts.poppins(fontSize: 11, color: statusColor),
                    ),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: statusColor),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildBlockchainContent(bool isDark, bool isUrdu) {
    final blockchainService = BlockchainService();

    return FutureBuilder<List<BlockchainRecord>>(
      future: blockchainService.getUserRecords(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ Blockchain Error: ${snapshot.error}');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 60, color: Colors.red.shade400),
                const SizedBox(height: 16),
                Text(
                  'Error loading blockchain records',
                  style: GoogleFonts.poppins(fontSize: 16, color: isDark ? Colors.white70 : Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final records = snapshot.data ?? [];

        if (records.isEmpty) {
          return _buildEmptyState(isDark, isUrdu);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            final shortHash = record.transactionHash.length > 24
                ? '${record.transactionHash.substring(0, 14)}...${record.transactionHash.substring(record.transactionHash.length - 14)}'
                : record.transactionHash;

            return GestureDetector(
              onTap: () => _showBlockchainDetailsDialog(record, isDark, isUrdu),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1E1E1E), const Color(0xFF2A2A2A)]
                        : [Colors.white, const Color(0xFFF8F9FA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: record.isHealthy ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (record.isHealthy ? Colors.green : Colors.orange).withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _showBlockchainDetailsDialog(record, isDark, isUrdu),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Plant Image with Gradient Background
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: record.isHealthy
                                    ? [Colors.green.shade400, Colors.green.shade700]
                                    : [Colors.orange.shade400, Colors.orange.shade700],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: (record.isHealthy ? Colors.green : Colors.orange).withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: (record.imagePath.isNotEmpty && File(record.imagePath).existsSync())
                                  ? Image.file(
                                File(record.imagePath),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) {
                                  return Center(
                                    child: Icon(
                                      record.isHealthy ? Icons.eco_rounded : Icons.healing_rounded,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  );
                                },
                              )
                                  : Center(
                                child: Icon(
                                  record.isHealthy ? Icons.eco_rounded : Icons.healing_rounded,
                                  color: Colors.white,
                                  size: 30,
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
                                  record.plantName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    // Condition Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: (record.isHealthy ? Colors.green : Colors.orange).withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: (record.isHealthy ? Colors.green : Colors.orange).withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        record.condition,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: record.isHealthy ? Colors.green : Colors.orange,
                                        ),
                                      ),
                                    ),
                                    // Confidence Badge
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
                                            '${(record.confidence * 100).toStringAsFixed(1)}%',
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
                                // Transaction Hash
                                Row(
                                  children: [
                                    Icon(Icons.link, size: 12, color: Colors.purple.shade400),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        shortHash,
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: isDark ? Colors.grey[500] : Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                // Timestamp
                                Row(
                                  children: [
                                    Icon(Icons.access_time, size: 10, color: Colors.grey.shade500),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatDateTime12Hour(record.timestamp),
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        color: isDark ? Colors.grey[500] : Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Verified Badge
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.green.shade400, Colors.green.shade700],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.verified,
                              size: 20,
                              color: Colors.white,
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
        );
      },
    );
  }

  Widget _buildEmptyState(bool isDark, bool isUrdu) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade300, Colors.purple.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(Icons.link_off, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 24),
            Text(
              'No Blockchain Records',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.purple.withOpacity(0.15) : Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'No blockchain transactions yet',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.purple.shade400),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Save a plant diagnosis to create a\ntamper-proof blockchain record',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlockchainDetailsDialog(BlockchainRecord record, bool isDark, bool isUrdu) {
    final formattedTime = _formatDateTime12Hour(record.timestamp);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      builder: (dialogContext) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Plant Image
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: record.isHealthy ? Colors.green.shade100 : Colors.orange.shade100,
                  border: Border.all(
                    color: record.isHealthy ? Colors.green : Colors.orange,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: (record.imagePath.isNotEmpty && File(record.imagePath).existsSync())
                      ? Image.file(File(record.imagePath), fit: BoxFit.cover)
                      : Icon(
                    record.isHealthy ? Icons.eco_rounded : Icons.healing_rounded,
                    size: 40,
                    color: record.isHealthy ? Colors.green : Colors.orange,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Center(
              child: Text(
                record.plantName,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 8),

            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: (record.isHealthy ? Colors.green : Colors.orange).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${record.condition} • ${(record.confidence * 100).toStringAsFixed(1)}%',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: record.isHealthy ? Colors.green : Colors.orange,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Divider(),

            // Transaction Info
            _buildInfoRow('Transaction Hash', record.transactionHash, isDark, isUrdu, isSelectable: true),
            const SizedBox(height: 12),
            _buildInfoRow('Data Hash', record.dataHash, isDark, isUrdu),
            const SizedBox(height: 12),
            _buildInfoRow('Recorded On', formattedTime, isDark, isUrdu),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark, bool isUrdu, {bool isSelectable = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: isSelectable
                ? SelectableText(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.purple,
              ),
            )
                : Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime12Hour(DateTime date) {
    int hour = date.hour;
    int minute = date.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '${date.day}/${date.month}/${date.year} at $hour12:${minute.toString().padLeft(2, '0')} $period';
  }

}