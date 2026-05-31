  import 'dart:async';
  import 'dart:io';
  import 'package:flutter/material.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:google_fonts/google_fonts.dart';
  import 'package:provider/provider.dart';
  import '../providers/task_provider.dart';
  import '../providers/theme_provider.dart';
  import '../providers/locale_provider.dart';
  import '../models/task.dart';
  import '../../services/notification_service.dart';

  class RemindersScreen extends StatefulWidget {
    final DateTime? initialDate;
    const RemindersScreen({super.key, this.initialDate});

    @override
    State<RemindersScreen> createState() => _RemindersScreenState();
  }

  class _RemindersScreenState extends State<RemindersScreen> {
    List<Map<String, dynamic>> _pendingReminders = [];
    List<Map<String, dynamic>> _completedReminders = [];
    bool _isLoading = true;
    int _selectedTabIndex = 0;
    Timer? _autoRefreshTimer;

    String t(BuildContext context, String key) {
      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final isUrdu = localeProvider.locale.languageCode == 'ur';

      if (!isUrdu) {
        switch (key) {
          case 'reminders': return 'Reminders';
          case 'pending': return 'Pending';
          case 'completed': return 'Completed';
          case 'pleaseLogin': return 'Please login';
          case 'noPendingReminders': return 'No pending reminders';
          case 'noCompletedReminders': return 'No completed reminders';
          case 'reminderDeleted': return '🗑️ Reminder deleted';
          case 'deleteReminder': return 'Delete Reminder?';
          case 'actionCannotBeUndone': return 'This action cannot be undone.';
          case 'delete': return 'Delete';
          case 'cancel': return 'Cancel';
          case 'details': return 'Details';
          case 'type': return 'Type';
          case 'date': return 'Date';
          case 'time': return 'Time';
          case 'status': return 'Status';
          case 'plant': return 'Plant';
          case 'water_needs': return 'Water Needs';
          case 'condition': return 'Condition';
          case 'close': return 'Close';
          case 'reminder_for': return 'Reminder for';
          case 'set_on': return 'Set on';
          case 'reminder_time': return 'Reminder Time';
          default: return key;
        }
      } else {
        switch (key) {
          case 'reminders': return 'یاد دہانیاں';
          case 'pending': return 'زیر التواء';
          case 'completed': return 'مکمل شدہ';
          case 'pleaseLogin': return 'براہ کرم لاگ ان کریں';
          case 'noPendingReminders': return 'کوئی زیر التواء یاد دہانی نہیں';
          case 'noCompletedReminders': return 'کوئی مکمل شدہ یاد دہانی نہیں';
          case 'reminderDeleted': return '🗑️ یاد دہانی حذف ہوگئی';
          case 'deleteReminder': return 'یاد دہانی حذف کریں؟';
          case 'actionCannotBeUndone': return 'یہ عمل واپس نہیں کیا جا سکتا۔';
          case 'delete': return 'حذف کریں';
          case 'cancel': return 'منسوخ کریں';
          case 'details': return 'تفصیلات';
          case 'type': return 'قسم';
          case 'date': return 'تاریخ';
          case 'time': return 'وقت';
          case 'status': return 'حیثیت';
          case 'plant': return 'پودا';
          case 'water_needs': return 'پانی کی ضرورت';
          case 'condition': return 'حالت';
          case 'close': return 'بند کریں';
          case 'reminder_for': return 'کی یاد دہانی';
          case 'set_on': return 'سیٹ کی گئی';
          case 'reminder_time': return 'یاد دہانی کا وقت';
          default: return key;
        }
      }
    }

    @override
    void initState() {
      super.initState();
      _loadAllReminders();
      _startAutoRefresh();

      NotificationService.onNotificationTap = (screen, taskId) {
        print('🔔 Notification tapped! Opening reminder: $taskId');
        if (taskId != null && mounted) {
          Future.delayed(Duration(milliseconds: 100), () {
            _openReminderDetails(taskId);
          });
        }
      };
    }
    void _openReminderDetails(String taskId) {
      for (var reminder in _pendingReminders) {
        if (reminder['id'] == taskId) {
          _showReminderDetails(reminder);
          return;
        }
      }

      for (var reminder in _completedReminders) {
        if (reminder['id'] == taskId) {
          _showReminderDetails(reminder);
          return;
        }
      }

      print('⚠️ Reminder with id $taskId not found');
    }

    @override
    void dispose() {
      _autoRefreshTimer?.cancel();
      super.dispose();
    }

    void _startAutoRefresh() {
      _autoRefreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
        if (mounted) {
          _loadAllReminders();
        } else {
          timer.cancel();
        }
      });
    }

    int _parseTimeToHour(String? time) {
      if (time == null || !time.contains(':')) return 0;
      try {
        final parts = time.split(' ');
        final timeStr = parts[0];
        final hourMin = timeStr.split(':');
        int hour = int.parse(hourMin[0]);
        if (parts.length > 1 && parts[1] == 'PM' && hour != 12) hour += 12;
        if (parts.length > 1 && parts[1] == 'AM' && hour == 12) hour = 0;
        return hour;
      } catch (e) {
        return 0;
      }
    }

    int _parseTimeToMinute(String? time) {
      if (time == null || !time.contains(':')) return 0;
      try {
        final parts = time.split(' ');
        final timeStr = parts[0];
        final hourMin = timeStr.split(':');
        return int.parse(hourMin[1]);
      } catch (e) {
        return 0;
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

    bool _isTaskTimePassed(DateTime taskDateTime) {
      return taskDateTime.isBefore(DateTime.now());
    }

    Future<void> _loadAllReminders() async {
      if (!mounted) return;
      setState(() => _isLoading = true);
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      try {
        final remindersSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('reminders')
            .orderBy('dateTime')
            .limit(100)
            .get();

        final pendingList = <Map<String, dynamic>>[];
        final completedList = <Map<String, dynamic>>[];

        for (var doc in remindersSnapshot.docs) {
          final data = doc.data();
          final isCompleted = data['isCompleted'] == true;
          final dateTime = (data['dateTime'] as Timestamp).toDate();

          bool shouldBeCompleted = !isCompleted && _isTaskTimePassed(dateTime);

          if (shouldBeCompleted) {
            await doc.reference.update({
              'isCompleted': true,
              'completedAt': FieldValue.serverTimestamp(),
            });
          }

          final reminderItem = {
            'id': doc.id,
            'type': data['type'] ?? 'care',
            'title': data['title'] ?? 'Care Reminder',
            'plantName': data['plantName'],
            'dateTime': dateTime,
            'emoji': data['emoji'] ?? '🌿',
            'colorValue': data['colorValue'],
            'waterNeeded': data['waterNeeded'],
            'condition': data['condition'],
            'reminderTime': data['reminderTime'],
            'createdAt': data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null,
            'completedAt': shouldBeCompleted ? DateTime.now() :
            (data['completedAt'] != null ? (data['completedAt'] as Timestamp).toDate() : null),
            'isCompleted': shouldBeCompleted || isCompleted,
          };

          if (shouldBeCompleted || isCompleted) {
            completedList.add(reminderItem);
          } else {
            pendingList.add(reminderItem);
          }
        }

        final taskProvider = Provider.of<TaskProvider>(context, listen: false);
        await taskProvider.loadUserTasks();

        for (var task in taskProvider.tasks) {
          final taskDateTime = DateTime(
            task.date.year, task.date.month, task.date.day,
            _parseTimeToHour(task.time), _parseTimeToMinute(task.time),
          );

          if (!task.isCompleted && _isTaskTimePassed(taskDateTime)) {
            await taskProvider.completeTask(task.id);
          }

          final taskItem = {
            'id': task.id,
            'type': 'task',
            'title': task.title,
            'plantName': task.plantName,
            'dateTime': taskDateTime,
            'emoji': _getTaskEmoji(task.title),
            'reminderTime': task.reminder,
            'createdAt': null,
            'completedAt': task.isCompleted ? taskDateTime : null,
            'isCompleted': task.isCompleted,
          };

          if (task.isCompleted) {
            completedList.add(taskItem);
          } else {
            pendingList.add(taskItem);
          }
        }

        pendingList.sort((a, b) => a['dateTime'].compareTo(b['dateTime']));
        completedList.sort((a, b) => (b['completedAt'] ?? b['dateTime']).compareTo(a['completedAt'] ?? a['dateTime']));

        if (mounted) {
          setState(() {
            _pendingReminders = pendingList;
            _completedReminders = completedList;
            _isLoading = false;
          });
        }
      } catch (e) {
        print('Error loading reminders: $e');
        if (mounted) setState(() => _isLoading = false);
      }
    }

    String _getTaskEmoji(String title) {
      if (title.contains('💧') || title.toLowerCase().contains('water')) return '💧';
      if (title.contains('🌱') || title.toLowerCase().contains('fertilizer')) return '🌱';
      if (title.contains('✂️') || title.toLowerCase().contains('prune')) return '✂️';
      if (title.contains('🏺') || title.toLowerCase().contains('repot')) return '🏺';
      if (title.contains('🐛') || title.toLowerCase().contains('pest')) return '🐛';
      return '📋';
    }

    String _getReminderStatus(Map<String, dynamic> item, bool isUrdu) {
      if (item['isCompleted'] == true) {
        return isUrdu ? 'مکمل شدہ' : 'Completed';
      }
      return isUrdu ? 'زیر التواء' : 'Pending';
    }

    Color _getReminderColor(Map<String, dynamic> item) {
      if (item['isCompleted'] == true) return Colors.green;
      return const Color(0xFF2E7D32);
    }

    String _getTypeText(String type, bool isUrdu) {
      String displayType = type;
      if (type == 'watering_reminder') {
        displayType = 'care';
      }

      if (isUrdu) {
        if (displayType == 'task') return 'کام';
        if (displayType == 'care') return 'دیکھ بھال';
        return 'یاد دہانی';
      } else {
        if (displayType == 'task') return 'Task';
        if (displayType == 'care') return 'Care';
        return 'Reminder';
      }
    }

    void _showReminderDetails(Map<String, dynamic> item) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      final isDark = themeProvider.isDarkMode;
      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final isUrdu = localeProvider.locale.languageCode == 'ur';

      final dateTime = item['dateTime'] as DateTime;
      final cardColor = _getReminderColor(item);
      final statusText = _getReminderStatus(item, isUrdu);
      final plantName = item['plantName'];
      final title = item['title'];
      final emoji = item['emoji'] ?? '🌿';
      final waterNeeded = item['waterNeeded'];
      final condition = item['condition'];
      final type = item['type'];
      final typeText = _getTypeText(type, isUrdu);
      final reminderTime = item['reminderTime'];
      final createdAt = item['createdAt'];
      final completedAt = item['completedAt'];
      final isCompleted = item['isCompleted'] == true;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        backgroundColor: Colors.transparent,
        builder: (context) => DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                // Drag handle
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),

                // Scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [cardColor, cardColor.withOpacity(0.7)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: cardColor.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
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
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: cardColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      statusText,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: cardColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Details Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.info_outline, size: 18, color: Colors.blue),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t(context, 'details'),
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Details Container
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _buildDetailRow(
                                icon: Icons.category,
                                label: t(context, 'type'),
                                value: typeText,
                                color: Colors.purple,
                                isDark: isDark,
                              ),
                              _buildDivider(isDark),
                              _buildDetailRow(
                                icon: Icons.calendar_today,
                                label: t(context, 'date'),
                                value: '${dateTime.day}/${dateTime.month}/${dateTime.year}',
                                color: Colors.blue,
                                isDark: isDark,
                              ),
                              _buildDivider(isDark),
                              _buildDetailRow(
                                icon: Icons.access_time,
                                label: t(context, 'time'),
                                value: _formatTime12Hour(dateTime),
                                color: Colors.green,
                                isDark: isDark,
                              ),
                              if (reminderTime != null) ...[
                                _buildDivider(isDark),
                                _buildDetailRow(
                                  icon: Icons.notifications_active,
                                  label: t(context, 'reminder_time'),
                                  value: reminderTime,
                                  color: Colors.orange,
                                  isDark: isDark,
                                ),
                              ],
                              if (createdAt != null) ...[
                                _buildDivider(isDark),
                                _buildDetailRow(
                                  icon: Icons.add_circle_outline,
                                  label: t(context, 'set_on'),
                                  value: '${createdAt.day}/${createdAt.month}/${createdAt.year} ${_formatTime12Hour(createdAt)}',
                                  color: Colors.teal,
                                  isDark: isDark,
                                ),
                              ],
                              if (completedAt != null) ...[
                                _buildDivider(isDark),
                                _buildDetailRow(
                                  icon: Icons.check_circle,
                                  label: t(context, 'completed'),
                                  value: '${completedAt.day}/${completedAt.month}/${completedAt.year} ${_formatTime12Hour(completedAt)}',
                                  color: Colors.green,
                                  isDark: isDark,
                                  valueColor: Colors.green,
                                ),
                              ],
                              _buildDivider(isDark),
                              _buildDetailRow(
                                icon: Icons.flag,
                                label: t(context, 'status'),
                                value: statusText,
                                color: cardColor,
                                isDark: isDark,
                                valueColor: cardColor,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Plant Section
                        if (plantName != null && plantName.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.green.withOpacity(0.3)),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.local_florist, size: 18, color: Colors.green),
                                    const SizedBox(width: 8),
                                    Text(
                                      t(context, 'plant'),
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(emoji, style: const TextStyle(fontSize: 20)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          plantName,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (waterNeeded != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.water_drop, size: 16, color: Colors.blue),
                                        const SizedBox(width: 8),
                                        Text(
                                          t(context, 'water_needs'),
                                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            waterNeeded,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (condition != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.health_and_safety, size: 16, color: Colors.orange),
                                        const SizedBox(width: 8),
                                        Text(
                                          t(context, 'condition'),
                                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            condition,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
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
                          const SizedBox(height: 16),
                        ],

                        // Close Button
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, size: 18),
                          label: Text(
                            t(context, 'close'),
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0C5F2C),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget _buildDetailRow({
      required IconData icon,
      required String label,
      required String value,
      required Color color,
      required bool isDark,
      Color? valueColor,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 90,
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? (isDark ? Colors.white : Colors.black87),
                ),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      );
    }

    Widget _buildDivider(bool isDark) {
      return Divider(
        height: 1,
        color: isDark ? Colors.grey[800] : Colors.grey[200],
      );
    }

    Future<void> _deleteReminder(String id, String type) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      try {
        if (type == 'task') {
          final taskProvider = Provider.of<TaskProvider>(context, listen: false);
          await taskProvider.deleteTask(id);
        } else {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('reminders')
              .doc(id)
              .delete();
        }

        await _loadAllReminders();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t(context, 'reminderDeleted')),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        print('Error deleting reminder: $e');
      }
    }

    void _confirmDelete(Map<String, dynamic> item) {
      final isDark = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            t(context, 'deleteReminder'),
            style: const TextStyle(color: Colors.red),
          ),
          content: Text('"${item['title']}" ${t(context, 'reminder_for')}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t(context, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteReminder(item['id'], item['type']);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(t(context, 'delete')),
            ),
          ],
        ),
      );
    }

    Widget _buildReminderCard(Map<String, dynamic> item, bool isDark, bool isUrdu) {
      final dateTime = item['dateTime'] as DateTime;
      final cardColor = _getReminderColor(item);
      final statusText = _getReminderStatus(item, isUrdu);
      final title = item['title'];
      final plantName = item['plantName'];
      final emoji = item['emoji'] ?? '🌿';
      final isCompleted = item['isCompleted'] == true;

      String displayTitle = title;
      if (plantName != null && plantName.isNotEmpty && !title.contains(plantName)) {
        displayTitle = '$emoji $plantName - $title';
      }

      return Dismissible(
        key: Key(item['id']),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.delete, color: Colors.white, size: 30),
        ),
        onDismissed: (direction) => _deleteReminder(item['id'], item['type']),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: cardColor.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardColor.withOpacity(0.3), width: 1),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cardColor, cardColor.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
                title: Text(
                  displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 10, color: cardColor),
                        const SizedBox(width: 3),
                        Text(
                          '${dateTime.day}/${dateTime.month}/${dateTime.year}',
                          style: GoogleFonts.poppins(fontSize: 10, color: cardColor),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.access_time, size: 10, color: cardColor),
                        const SizedBox(width: 3),
                        Text(
                          _formatTime12Hour(dateTime),
                          style: GoogleFonts.poppins(fontSize: 10, color: cardColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          isCompleted ? Icons.check_circle : Icons.pending,
                          size: 12,
                          color: cardColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: cardColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                onTap: () => _showReminderDetails(item),
              ),
            ),
          ),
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

      if (user == null) {
        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
          appBar: AppBar(
            title: Text(t(context, 'reminders'), style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            backgroundColor: const Color(0xFF0C5F2C),
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(child: Text(t(context, 'pleaseLogin'))),
        );
      }

      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F9F0),
        appBar: AppBar(
          title: Text(
            t(context, 'reminders'),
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
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 0 ? const Color(0xFFFF8F00) : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            t(context, 'pending'),
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: _selectedTabIndex == 0 ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 1 ? const Color(0xFFFF8F00) : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            t(context, 'completed'),
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: _selectedTabIndex == 1 ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _selectedTabIndex == 0
            ? _pendingReminders.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade300),
              const SizedBox(height: 16),
              Text(
                t(context, 'noPendingReminders'),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),
        )
            : RefreshIndicator(
          onRefresh: _loadAllReminders,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: _pendingReminders.length,
            itemBuilder: (context, index) => _buildReminderCard(_pendingReminders[index], isDark, isUrdu),
          ),
        )
            : _completedReminders.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                t(context, 'noCompletedReminders'),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),
        )
            : RefreshIndicator(
          onRefresh: _loadAllReminders,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: _completedReminders.length,
            itemBuilder: (context, index) => _buildReminderCard(_completedReminders[index], isDark, isUrdu),
          ),
        ),
      );
    }
  }