import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../models/task.dart';
import '../widgets/calendar/stats_card.dart';
import '../widgets/calendar/filter_chip.dart';
import '../widgets/calendar/task_card.dart';
import '../widgets/calendar/upcoming_card.dart';
import '../widgets/calendar/add_task_dialog.dart';
import '../screens/reminders_screen.dart';
import '../../services/notification_service.dart';

class CareCalendarScreen extends StatefulWidget {
  const CareCalendarScreen({super.key});

  @override
  State<CareCalendarScreen> createState() => _CareCalendarScreenState();
}

class _CareCalendarScreenState extends State<CareCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  final List<String> _filters = [
    'All',
    '💧 Watering',
    '🌱 Fertilizing',
    '✂️ Pruning',
    '🏺 Repotting',
    '🐛 Pest Control'
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).setSelectedDate(_focusedDay);
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() {});
    });
  }

  String _translate(String key, bool isUrdu) {
    if (!isUrdu) {
      switch (key) {
        case 'care_calendar': return 'Care Calendar';
        case 'tasks_with_reminders': return 'Tasks with Reminders';
        case 'no_reminder_tasks': return 'No tasks with reminders';
        case 'show_reminder_tasks': return 'Show tasks with reminders';
        case 'today_tasks': return "Today's Tasks";
        case 'tomorrow_tasks': return "Tomorrow's Tasks";
        case 'no_tasks': return 'No tasks scheduled';
        case 'add_first_task': return 'Add Your First Task';
        case 'upcoming_this_week': return 'Upcoming This Week';
        default: return key;
      }
    } else {
      switch (key) {
        case 'care_calendar': return 'دیکھ بھال کیلنڈر';
        case 'tasks_with_reminders': return 'یاد دہانیوں والے کام';
        case 'no_reminder_tasks': return 'کوئی یاد دہانی والا کام نہیں';
        case 'show_reminder_tasks': return 'یاد دہانی والے کام دکھائیں';
        case 'today_tasks': return 'آج کے کام';
        case 'tomorrow_tasks': return 'کل کے کام';
        case 'no_tasks': return 'کوئی کام نہیں';
        case 'add_first_task': return 'اپنا پہلا کام شامل کریں';
        case 'upcoming_this_week': return 'اس ہفتے آنے والے کام';
        default: return key;
      }
    }
  }

  void _showReminderTasks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RemindersScreen()),
    );
  }

  void _addNewTask() {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    showDialog(
      context: context,
      builder: (dialogContext) => AddTaskDialog(
        onTaskAdded: (newTask) async {
          await Provider.of<TaskProvider>(context, listen: false).addTask(newTask);
          setState(() {});
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isUrdu ? 'نیا کام شامل ہوگیا!' : '✓ "${newTask.title}" added!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        parentContext: context,
      ),
    );
  }

  Future<void> _refreshStats() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF4F9F4),
      appBar: AppBar(
        title: Text(
          _translate('care_calendar', isUrdu),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF2E7D32),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: _showReminderTasks,
            tooltip: _translate('show_reminder_tasks', isUrdu),
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          final selectedDate = _selectedDay ?? DateTime.now();
          final tasksForDate = taskProvider.getFilteredTasksForDate(selectedDate);
          final upcomingTasks = taskProvider.getUpcomingTasks();

          return RefreshIndicator(
            onRefresh: _refreshStats,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  StatsCard(
                    totalEvents: taskProvider.totalActiveTasks,
                    completedCount: taskProvider.completedTasksCount,
                    upcomingCount: taskProvider.upcomingCount,
                  ),
                  const SizedBox(height: 16),
                  FilterChips(
                    filters: _filters,
                    selectedFilter: taskProvider.selectedFilter,
                    onFilterSelected: (filter) => taskProvider.setFilter(filter),
                  ),
                  const SizedBox(height: 12),
                  _buildCalendar(taskProvider, isDark),
                  const SizedBox(height: 20),
                  _buildTasksHeader(tasksForDate.length, selectedDate, isDark, isUrdu),
                  const SizedBox(height: 12),
                  if (tasksForDate.isEmpty)
                    _buildEmptyState(isDark, isUrdu)
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: tasksForDate.map((task) => TaskCard(
                          task: task,
                          onDelete: () async {
                            final user = FirebaseAuth.instance.currentUser;
                            if (user != null) {
                              // STEP 1: CANCEL NOTIFICATION TIMER FIRST
                              await NotificationService.cancelTaskReminder(task.id);
                              print('✅ Notification timer cancelled for: ${task.id}');

                              // STEP 2: DELETE FROM TASKS COLLECTION
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .collection('tasks')
                                  .doc(task.id)
                                  .delete();

                              // STEP 3: DELETE RELATED REMINDERS
                              final remindersQuery = await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .collection('reminders')
                                  .where('taskId', isEqualTo: task.id)
                                  .get();
                              for (var doc in remindersQuery.docs) {
                                await doc.reference.delete();
                              }
                            }

                            // STEP 4: DELETE FROM TASK PROVIDER
                            taskProvider.deleteTask(task.id);
                            await _refreshStats();

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🗑️ Task deleted!'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        )).toList(),
                      ),
                    ),
                  if (upcomingTasks.isNotEmpty)
                    _buildUpcomingSection(upcomingTasks, isDark, isUrdu),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewTask,
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildCalendar(TaskProvider taskProvider, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.grey.withAlpha(20), blurRadius: 12, spreadRadius: 2)],
      ),
      child: TableCalendar<Task>(
        firstDay: DateTime.utc(2024, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: _calendarFormat,
        eventLoader: (day) => taskProvider.tasks.where((task) =>
        task.date.year == day.year &&
            task.date.month == day.month &&
            task.date.day == day.day
        ).toList(),
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarStyle: CalendarStyle(
          todayDecoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
          selectedDecoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
          markersMaxCount: 2,
          markerDecoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
          markerSize: 6,
          weekendTextStyle: const TextStyle(color: Colors.redAccent),
          defaultTextStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 13),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF2E7D32)),
          leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
          rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
        ),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          taskProvider.setSelectedDate(selectedDay);
        },
        onFormatChanged: (format) => setState(() => _calendarFormat = format),
        onPageChanged: (focusedDay) => setState(() => _focusedDay = focusedDay),
        calendarBuilders: CalendarBuilders<Task>(
          markerBuilder: (context, date, events) {
            if (taskProvider.hasTaskMatchingFilter(date)) {
              return Positioned(
                right: 1,
                bottom: 1,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
              );
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildTasksHeader(int taskCount, DateTime date, bool isDark, bool isUrdu) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFF2E7D32).withAlpha(25), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.task_alt, color: Color(0xFF2E7D32), size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                _formatDateHeader(date, isUrdu),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF2E7D32)),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF2E7D32).withAlpha(25), borderRadius: BorderRadius.circular(20)),
            child: Text('$taskCount', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2E7D32))),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, bool isUrdu) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.event_busy, size: 70, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(_translate('no_tasks', isUrdu),
              style: TextStyle(fontSize: 16, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _addNewTask,
            icon: const Icon(Icons.add, size: 18),
            label: Text(_translate('add_first_task', isUrdu)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingSection(List<Task> upcomingTasks, bool isDark, bool isUrdu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.withAlpha(25), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.upcoming, color: Colors.orange, size: 22),
                ),
                const SizedBox(width: 12),
                Text(_translate('upcoming_this_week', isUrdu),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
                        color: isDark ? Colors.orange.shade300 : Colors.orange.shade700)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 115,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: upcomingTasks.length,
              itemBuilder: (context, index) => UpcomingCard(task: upcomingTasks[index]),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateHeader(DateTime date, bool isUrdu) {
    final now = DateTime.now();
    if (isSameDay(date, now)) return _translate('today_tasks', isUrdu);
    if (isSameDay(date, now.add(const Duration(days: 1)))) return _translate('tomorrow_tasks', isUrdu);
    return DateFormat('EEEE, MMM d').format(date);
  }
}