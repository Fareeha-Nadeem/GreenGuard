import 'dart:async';
import 'package:background_fetch/background_fetch.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart' as smtp;
import 'package:connectivity_plus/connectivity_plus.dart';

// Headless task for when app is terminated
@pragma('vm:entry-point')
void callbackDispatcher() {
  BackgroundFetch.registerHeadlessTask(callbackDispatcher);
  print('🔔 Headless background task registered');
}

// Register background fetch callback
void registerBackgroundFetch() async {
  // Configure Background Fetch
  await BackgroundFetch.configure(
    BackgroundFetchConfig(
      minimumFetchInterval: 15,
      stopOnTerminate: false,
      enableHeadless: true,
      requiresBatteryNotLow: false,
      requiresCharging: false,
      requiresStorageNotLow: false,
      requiresDeviceIdle: false,
      requiredNetworkType: NetworkType.ANY,
    ),
        (String taskId) async {
      print('🔔 Background Fetch triggered: $taskId');

      // Execute your reminder checker
      await executeBackgroundTask();

      // Must signal completion
      BackgroundFetch.finish(taskId);
    },
        (String taskId) async {
      // Timeout callback
      print('⏰ Background Fetch timeout: $taskId');
      BackgroundFetch.finish(taskId);
    },
  );

  // Check status
  final status = await BackgroundFetch.status;
  print('✅ Background Fetch status: $status');
}

// Main background task executor
Future<void> executeBackgroundTask() async {
  print('🔔 Background task executing...');

  try {
    // Check internet connectivity first
    final List<ConnectivityResult> connectivityResults = await Connectivity().checkConnectivity();
    final bool isConnected = connectivityResults.any((result) => result != ConnectivityResult.none);

    if (!isConnected) {
      print('⚠️ No internet connection in background, skipping...');
      return;
    }

    // Get current user
    final User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await _checkAndSendReminders(user);
      await _checkMissedReminders(user);
    } else {
      print('⚠️ No logged in user in background');
    }

  } catch (e) {
    print('❌ Background task error: $e');
  }
}

Future<void> _checkAndSendReminders(User user) async {
  try {
    final DateTime now = DateTime.now();
    final Timestamp nowTimestamp = Timestamp.fromDate(now);

    print('🔍 Checking reminders for user: ${user.email} at $now');

    final QuerySnapshot remindersSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('reminders')
        .where('dateTime', isLessThanOrEqualTo: nowTimestamp)
        .where('isCompleted', isEqualTo: false)
        .limit(10)
        .get();

    print('📋 Found ${remindersSnapshot.docs.length} pending reminders due now');

    for (QueryDocumentSnapshot doc in remindersSnapshot.docs) {
      final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      final String reminderId = doc.id;

      print('📧 Processing reminder: ${data['title']}');

      await _showBackgroundNotification(
        title: data['title'] ?? 'Plant Care Reminder',
        body: 'Time to care for ${data['plantName'] ?? 'your plant'}!',
        taskId: reminderId,
      );

      if (user.email != null && user.email!.isNotEmpty) {
        await _sendBackgroundEmail(
          toEmail: user.email!,
          title: data['title'] ?? 'Plant Care Reminder',
          plantName: data['plantName'] ?? 'Your Plant',
          taskId: reminderId,
          scheduledTime: (data['dateTime'] as Timestamp).toDate(),
        );
      }

      await doc.reference.update({
        'isCompleted': true,
        'completedAt': FieldValue.serverTimestamp(),
        'sentAt': FieldValue.serverTimestamp(),
      });

      print('✅ Reminder processed: ${data['title']}');
    }

  } catch (e) {
    print('❌ Error checking reminders: $e');
  }
}

// Check for missed reminders (when internet was off)
Future<void> _checkMissedReminders(User user) async {
  try {
    final DateTime now = DateTime.now();
    final Timestamp nowTimestamp = Timestamp.fromDate(now);

    print('🔍 Checking for MISSED reminders (internet was off)');

    final QuerySnapshot missedReminders = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('reminders')
        .where('dateTime', isLessThanOrEqualTo: nowTimestamp)
        .where('isCompleted', isEqualTo: false)
        .get();

    final List<QueryDocumentSnapshot> actualMissed = [];
    for (QueryDocumentSnapshot doc in missedReminders.docs) {
      final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      final dynamic dateTimeValue = data['dateTime'];
      if (dateTimeValue == null) continue;

      final DateTime reminderTime = (dateTimeValue as Timestamp).toDate();
      final int diffInMinutes = now.difference(reminderTime).inMinutes;

      if (diffInMinutes > 5) {
        actualMissed.add(doc);
      }
    }

    if (actualMissed.isEmpty) {
      print('📋 No missed reminders found');
      return;
    }

    print('📋 Found ${actualMissed.length} MISSED reminders (internet was off)');

    for (QueryDocumentSnapshot doc in actualMissed) {
      final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      final String reminderId = doc.id;
      final dynamic dateTimeValue = data['dateTime'];
      if (dateTimeValue == null) continue;

      final DateTime reminderTime = (dateTimeValue as Timestamp).toDate();

      print('📧 Sending MISSED reminder: ${data['title']} (was due at $reminderTime)');

      await _showBackgroundNotification(
        title: '⏰ Missed: ${data['title'] ?? 'Plant Care Reminder'}',
        body: 'This reminder was due at ${_formatTime(reminderTime)}! Care for ${data['plantName'] ?? 'your plant'} now.',
        taskId: reminderId,
      );

      if (user.email != null && user.email!.isNotEmpty) {
        await _sendMissedBackgroundEmail(
          toEmail: user.email!,
          title: data['title'] ?? 'Plant Care Reminder',
          plantName: data['plantName'] ?? 'Your Plant',
          taskId: reminderId,
          scheduledTime: reminderTime,
        );
      }

      await doc.reference.update({
        'isCompleted': true,
        'completedAt': FieldValue.serverTimestamp(),
        'sentAtNetOn': FieldValue.serverTimestamp(),
        'wasMissed': true,
      });

      print('✅ Missed reminder sent: ${data['title']}');
    }

  } catch (e) {
    print('❌ Error checking missed reminders: $e');
  }
}

String _formatTime(DateTime time) {
  int hour = time.hour;
  int minute = time.minute;
  String period = hour >= 12 ? 'PM' : 'AM';
  int hour12 = hour % 12;
  hour12 = hour12 == 0 ? 12 : hour12;
  return '$hour12:${minute.toString().padLeft(2, '0')} $period';
}

// Show notification from background
Future<void> _showBackgroundNotification({
  required String title,
  required String body,
  required String taskId,
}) async {
  final FlutterLocalNotificationsPlugin localNotifications =
  FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');
  const DarwinInitializationSettings iosSettings =
  DarwinInitializationSettings();
  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await localNotifications.initialize(initSettings);

  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'background_channel',
    'Background Notifications',
    channelDescription: 'Background task notifications',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
  );

  const NotificationDetails details = NotificationDetails(
    android: androidDetails,
    iOS: DarwinNotificationDetails(),
  );

  await localNotifications.show(
    taskId.hashCode,
    '🌱 $title',
    body,
    details,
    payload: 'reminders|$taskId',
  );

  print('✅ Background notification shown: $title');
}

// Send regular email from background
Future<void> _sendBackgroundEmail({
  required String toEmail,
  required String title,
  required String plantName,
  required String taskId,
  required DateTime scheduledTime,
}) async {
  try {
    const String username = 'fareehan506@gmail.com';
    const String password = 'mwvm bcwh ldnz arcy';

    final smtp.SmtpServer smtpServer = smtp.gmail(username, password);
    final String formattedTime = _formatTime(scheduledTime);

    final mailer.Message message = mailer.Message()
      ..from = mailer.Address(username, 'GreenGuard 🌱')
      ..recipients.add(toEmail)
      ..subject = '🌿 Plant Care Reminder: $title'
      ..html = """
        <div style="font-family: Arial, sans-serif; padding: 20px; background: #f0fdf4;">
          <div style="max-width: 500px; margin: 0 auto; background: white; padding: 25px; border-radius: 20px;">
            <h2 style="color: #2e7d32;">🌱 GreenGuard Reminder</h2>
            <p><strong>$title</strong></p>
            <p>Plant: <strong>$plantName</strong></p>
            <p>Time: <strong>$formattedTime</strong></p>
            <div style="background: #e8f5e9; padding: 15px; border-radius: 12px; margin: 15px 0;">
              <p>📱 Open GreenGuard app to mark this task as complete.</p>
            </div>
            <hr>
            <p style="color: #888;">💚 Keep your plants healthy & happy!</p>
          </div>
        </div>
      """;

    await mailer.send(message, smtpServer);
    print('✅ Background email sent to: $toEmail');

  } catch (e) {
    print('❌ Background email error: $e');
  }
}

// Send missed email (when internet was off)
Future<void> _sendMissedBackgroundEmail({
  required String toEmail,
  required String title,
  required String plantName,
  required String taskId,
  required DateTime scheduledTime,
}) async {
  try {
    const String username = 'fareehan506@gmail.com';
    const String password = 'mwvm bcwh ldnz arcy';

    final smtp.SmtpServer smtpServer = smtp.gmail(username, password);
    final String formattedTime = _formatTime(scheduledTime);

    final mailer.Message message = mailer.Message()
      ..from = mailer.Address(username, 'GreenGuard 🌱')
      ..recipients.add(toEmail)
      ..subject = '⏰ Missed Reminder: $title'
      ..html = """
        <div style="font-family: Arial, sans-serif; padding: 20px; background: #fff3e0;">
          <div style="max-width: 500px; margin: 0 auto; background: white; padding: 25px; border-radius: 20px;">
            <h2 style="color: #e65100;">⏰ Missed Plant Care Reminder</h2>
            <p><strong>$title</strong></p>
            <p>Plant: <strong>$plantName</strong></p>
            <p>Original Time: <strong>$formattedTime</strong></p>
            <div style="background: #fff3e0; padding: 15px; border-radius: 12px; margin: 15px 0;">
              <p>📱 This reminder was missed due to no internet connection.</p>
              <p>Please open GreenGuard app and take care of your plant now!</p>
            </div>
            <hr>
            <p style="color: #888;">💚 Keep your plants healthy & happy!</p>
          </div>
        </div>
      """;

    await mailer.send(message, smtpServer);
    print('✅ Missed background email sent to: $toEmail');

  } catch (e) {
    print('❌ Missed background email error: $e');
  }
}