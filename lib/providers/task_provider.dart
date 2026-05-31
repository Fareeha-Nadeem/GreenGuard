import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';
import '../services/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  String _selectedFilter = 'All';
  DateTime? _selectedDate;
  StreamSubscription<QuerySnapshot>? _tasksSubscription;
  bool _isInitialized = false;

  List<Task> get tasks => _tasks;
  String get selectedFilter => _selectedFilter;
  DateTime? get selectedDate => _selectedDate;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  TaskProvider() {
    _initialize();
  }

  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;
  bool get _isUserLoggedIn => _currentUserId != null;

  Future<void> _initialize() async {
    await Future.delayed(Duration.zero);
    if (_isUserLoggedIn) {
      _loadTasks();
      _startAutoCompleteChecker();
    }
  }

  void _startAutoCompleteChecker() {
    _checkAndAutoCompleteTasks();
  }

  Future<void> _checkAndAutoCompleteTasks() async {
    if (!_isUserLoggedIn) return;

    final now = DateTime.now();
    bool hasChanges = false;

    for (int i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];

      if (!task.isCompleted && task.fullDateTime.isBefore(now)) {
        _tasks[i] = task.copyWith(isCompleted: true);
        hasChanges = true;

        await _firestore
            .collection('users')
            .doc(_currentUserId)
            .collection('tasks')
            .doc(task.id)
            .update({
          'isCompleted': true,
          'completedAt': FieldValue.serverTimestamp(),
        });

        print('✅ Auto-completed task: ${task.title}');
      }
    }

    if (hasChanges) {
      notifyListeners();
    }

    Future.delayed(const Duration(seconds: 30), _checkAndAutoCompleteTasks);
  }

  int _parseTimeToHour(String time) {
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

  int _parseTimeToMinute(String time) {
    try {
      final parts = time.split(' ');
      final timeStr = parts[0];
      final hourMin = timeStr.split(':');
      return int.parse(hourMin[1]);
    } catch (e) {
      return 0;
    }
  }

  Future<void> loadUserTasks() async {
    if (_tasksSubscription != null) {
      return;
    }
    _loadTasks();
  }

  void _loadTasks() {
    if (!_isUserLoggedIn) {
      print('❌ User not logged in, cannot load tasks');
      return;
    }

    print('✅ Loading tasks from Firestore for user: $_currentUserId');

    _tasksSubscription = _firestore
        .collection('users')
        .doc(_currentUserId)
        .collection('tasks')
        .snapshots()
        .listen((snapshot) {
      print('📊 Received ${snapshot.docs.length} tasks from Firestore');

      _tasks = snapshot.docs.map((doc) {
        final data = doc.data();
        return Task(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          type: data['type'] ?? 'General',
          date: (data['date'] as Timestamp).toDate(),
          time: data['time'] ?? '12:00',
          reminder: data['reminder'] ?? 'On time',
          isImportant: data['isImportant'] ?? false,
          isCompleted: data['isCompleted'] ?? false,
          plantName: data['plantName'],
        );
      }).toList();

      print('✅ Tasks loaded: ${_tasks.length}');
      notifyListeners();
    }, onError: (error) {
      print('❌ Error loading tasks: $error');
    });
  }

  Future<void> addTask(Task task) async {
    if (!_isUserLoggedIn) {
      print('❌ User not logged in, cannot add task');
      return;
    }

    print('➕ Adding task: ${task.title}');

    try {
      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('tasks')
          .doc(task.id)
          .set({
        'title': task.title,
        'description': task.description,
        'type': task.type,
        'date': Timestamp.fromDate(task.date),
        'time': task.time,
        'reminder': task.reminder,
        'isImportant': task.isImportant,
        'isCompleted': task.isCompleted,
        'plantName': task.plantName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Task saved to Firestore: ${task.title}');

      _tasks.add(task);
      notifyListeners();

      // DIRECT NOTIFICATION SCHEDULING
      await _scheduleNotificationDirectly(task);

    } catch (e) {
      print('❌ Error adding task: $e');
      rethrow;
    }
  }

  Future<void> _scheduleNotificationDirectly(Task task) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ No user logged in');
        return;
      }

      final taskDateTime = DateTime(
        task.date.year, task.date.month, task.date.day,
        _parseTimeToHour(task.time), _parseTimeToMinute(task.time),
      );

      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('📧 DIRECT SCHEDULING FOR TASK: ${task.title}');
      print('   Task DateTime: $taskDateTime');
      print('   Reminder Setting: ${task.reminder}');

      Duration reminderDuration = Duration.zero;
      switch (task.reminder) {
        case 'On time': reminderDuration = Duration.zero; break;
        case '5 min before': reminderDuration = const Duration(minutes: 5); break;
        case '10 min before': reminderDuration = const Duration(minutes: 10); break;
        case '30 min before': reminderDuration = const Duration(minutes: 30); break;
        case '1 hour before': reminderDuration = const Duration(hours: 1); break;
        case '1 day before': reminderDuration = const Duration(days: 1); break;
      }

      final notificationTime = taskDateTime.subtract(reminderDuration);
      print('   Notification Time: $notificationTime');
      print('   Current Time: ${DateTime.now()}');

      if (notificationTime.isAfter(DateTime.now())) {
        final userEmail = user.email;
        print('   User Email: $userEmail');
        print('   Plant Name: ${task.plantName}');

        await NotificationService.scheduleTaskReminder(
          taskId: task.id,
          title: task.title,
          body: task.description.isNotEmpty ? task.description : 'Time for: ${task.title}',
          scheduledTime: notificationTime,
          userEmail: userEmail,
          plantName: task.plantName,
          emoji: _getEmojiForTaskType(task.type),
          reminderType: _getReminderType(task.type),
          waterNeeded: _getWaterNeeded(task.type),
          condition: task.description,
        );

        print('✅ NOTIFICATION SCHEDULED DIRECTLY!');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      } else {
        print('⚠️ Notification time is in past, not scheduling');
      }
    } catch (e) {
      print('❌ Error in direct scheduling: $e');
    }
  }

  String _getEmojiForTaskType(String type) {
    if (type.contains('💧') || type.contains('Watering')) return '💧';
    if (type.contains('🌱') || type.contains('Fertilizing')) return '🌱';
    if (type.contains('✂️') || type.contains('Pruning')) return '✂️';
    if (type.contains('🏺') || type.contains('Repotting')) return '🏺';
    if (type.contains('🐛') || type.contains('Pest')) return '🐛';
    return '📋';
  }

  String _getReminderType(String type) {
    if (type.contains('Watering')) return 'watering';
    if (type.contains('Fertilizing')) return 'fertilizing';
    if (type.contains('Pruning')) return 'pruning';
    if (type.contains('Repotting')) return 'repotting';
    if (type.contains('Pest')) return 'pest_control';
    return 'task';
  }

  String _getWaterNeeded(String type) {
    if (type.contains('Watering')) return 'Check soil moisture before watering';
    if (type.contains('Fertilizing')) return 'Use balanced fertilizer';
    return '';
  }

  Future<void> editTask(Task updatedTask) async {
    if (!_isUserLoggedIn) return;

    print('✏️ Editing task: ${updatedTask.title}');

    try {
      await NotificationService.cancelTaskReminder(updatedTask.id);

      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('tasks')
          .doc(updatedTask.id)
          .update({
        'title': updatedTask.title,
        'description': updatedTask.description,
        'type': updatedTask.type,
        'date': Timestamp.fromDate(updatedTask.date),
        'time': updatedTask.time,
        'reminder': updatedTask.reminder,
        'isImportant': updatedTask.isImportant,
        'isCompleted': updatedTask.isCompleted,
        'plantName': updatedTask.plantName,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }

      await _scheduleNotificationDirectly(updatedTask);
      print('✅ Task updated: ${updatedTask.title}');

    } catch (e) {
      print('❌ Error editing task: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    if (!_isUserLoggedIn) return;

    print('🗑️ Deleting task: $taskId');

    try {
      await NotificationService.cancelTaskReminder(taskId);

      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('tasks')
          .doc(taskId)
          .delete();

      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();
      print('✅ Task deleted: $taskId');

    } catch (e) {
      print('❌ Error deleting task: $e');
    }
  }

  Future<void> completeTask(String taskId) async {
    if (!_isUserLoggedIn) return;

    print('✅ Completing task: $taskId');

    try {
      await NotificationService.cancelTaskReminder(taskId);

      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('tasks')
          .doc(taskId)
          .update({
        'isCompleted': true,
        'completedAt': FieldValue.serverTimestamp(),
      });

      final index = _tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        final oldTask = _tasks[index];
        _tasks[index] = Task(
          id: oldTask.id,
          title: oldTask.title,
          description: oldTask.description,
          type: oldTask.type,
          date: oldTask.date,
          time: oldTask.time,
          reminder: oldTask.reminder,
          isImportant: oldTask.isImportant,
          isCompleted: true,
          plantName: oldTask.plantName,
        );
        notifyListeners();
      }

      print('✅ Task completed: $taskId');

    } catch (e) {
      print('❌ Error completing task: $e');
    }
  }

  Future<void> clearUserTasks() async {
    await _tasksSubscription?.cancel();
    _tasks.clear();
    _isInitialized = false;
    notifyListeners();
  }

  // Getter methods
  List<Task> getTasksForDate(DateTime date) {
    return _tasks.where((task) =>
    task.date.year == date.year &&
        task.date.month == date.month &&
        task.date.day == date.day &&
        !task.isCompleted
    ).toList();
  }

  List<Task> getFilteredTasksForDate(DateTime date) {
    final dateTasks = getTasksForDate(date);
    if (_selectedFilter == 'All') return dateTasks;
    return dateTasks.where((task) => task.type == _selectedFilter).toList();
  }

  bool hasTaskMatchingFilter(DateTime date) {
    final dateTasks = getTasksForDate(date);
    if (_selectedFilter == 'All') return dateTasks.isNotEmpty;
    return dateTasks.any((task) => task.type == _selectedFilter);
  }

  List<Task> getUpcomingTasks() {
    final now = DateTime.now();
    final end = now.add(const Duration(days: 7));
    return _tasks.where((task) =>
    !task.isCompleted &&
        task.date.isAfter(now.subtract(const Duration(days: 1))) &&
        task.date.isBefore(end)
    ).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  int get totalActiveTasks => _tasks.where((t) => !t.isCompleted).length;
  int get completedTasksCount => _tasks.where((t) => t.isCompleted).length;
  int get upcomingCount => getUpcomingTasks().length;

  Future<void> refreshTasks() async {
    if (_tasksSubscription != null) {
      notifyListeners();
    } else {
      _loadTasks();
    }
  }
}