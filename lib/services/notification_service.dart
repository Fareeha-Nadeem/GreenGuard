import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart' as smtp;

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  static final Map<String, Timer> _notificationTimers = {};
  static final Map<String, Timer> _emailTimers = {};
  static Function(String, String?)? onNotificationTap;

  static Future<void> initialize() async {
    // Initialize timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: true,
    );

    print('📱 Notification permission: ${settings.authorizationStatus}');

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    String? token = await _fcm.getToken();
    print('📱 FCM Token: $token');

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message.data['screen'], message.data['taskId']);
    });
  }

  static void _onNotificationTap(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload != null) {
      final parts = payload.split('|');
      final screen = parts[0];
      final taskId = parts.length > 1 ? parts[1] : null;
      _handleNotificationTap(screen, taskId);
    }
  }

  static void _handleNotificationTap(String? screen, String? taskId) {
    print('🔔 Notification tapped! Screen: $screen, TaskId: $taskId');
    if (onNotificationTap != null) {
      onNotificationTap!(screen ?? 'reminders', taskId);
    }
  }

  static void _showLocalNotification(RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'plant_care_channel',
      'Plant Care',
      channelDescription: 'Plant care reminders and alerts',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      notification?.title ?? 'GreenGuard',
      notification?.body ?? 'Time to care for your plant!',
      details,
      payload: message.data['screen'] ?? 'reminders',
    );
  }

  static Future<void> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? userEmail,
    String? plantName,
    String? emoji,
    String? reminderType,
    String? waterNeeded,
    String? condition,
    int? colorValue,
  }) async {
    try {
      final now = DateTime.now();

      if (scheduledTime.isBefore(now)) {
        print('⚠️ Cannot schedule notification in the past');
        return;
      }

      final delay = scheduledTime.difference(now);

      if (delay.inSeconds <= 0) {
        print('⚠️ Invalid delay, skipping schedule');
        return;
      }

      final cardData = {
        'taskId': taskId,
        'title': title,
        'body': body,
        'plantName': plantName ?? 'Your Plant',
        'emoji': emoji ?? '🌿',
        'reminderType': reminderType ?? 'reminder',
        'waterNeeded': waterNeeded,
        'condition': condition,
        'colorValue': colorValue ?? 0xFF4CAF50,
        'scheduledTime': scheduledTime.toIso8601String(),
      };

      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('🔔 SCHEDULING REMINDER');
      print('   Task: $title');
      print('   Plant: $plantName');
      print('   Scheduled Time: ${_formatDateTime(scheduledTime)}');
      print('   Delay: ${delay.inMinutes} minutes');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      // NOTIFICATION TRIGGER WITH TIMER STORAGE
      final notificationTimer = Timer(delay, () async {
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('🔔 NOTIFICATION TRIGGERED AT: ${DateTime.now()}');
        print('   Task: $title');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        await _showRichNotification(cardData);
      });
      _notificationTimers[taskId] = notificationTimer;
      print('✅ Notification timer stored for: $taskId');

      // EMAIL TRIGGER WITH TIMER STORAGE
      if (userEmail != null && userEmail.isNotEmpty) {
        if (_emailTimers.containsKey(taskId)) {
          _emailTimers[taskId]?.cancel();
          _emailTimers.remove(taskId);
        }

        final emailTimer = Timer(delay, () async {
          print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          print('📧 EMAIL TRIGGERED AT: ${DateTime.now()}');
          print('   Sending email to: $userEmail');
          print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          await _sendRichEmailReminder(toEmail: userEmail, cardData: cardData);
        });
        _emailTimers[taskId] = emailTimer;
        print('✅ Email timer stored for: $taskId');
      }

      print('✅ Reminder scheduled successfully!');
    } catch (e) {
      print('❌ Failed to schedule reminder: $e');
    }
  }

  static Future<void> _showRichNotification(Map<String, dynamic> cardData) async {
    final title = cardData['title'];
    final plantName = cardData['plantName'];
    final emoji = cardData['emoji'];
    final reminderType = cardData['reminderType'];
    final waterNeeded = cardData['waterNeeded'];
    final condition = cardData['condition'];
    final scheduledTime = DateTime.parse(cardData['scheduledTime']);

    String notificationBody = '';

    if (plantName != null && plantName != 'Your Plant') {
      notificationBody += '🌱 Plant: $plantName\n';
    }
    if (reminderType != null && reminderType != 'reminder') {
      notificationBody += '📋 Type: ${reminderType.toUpperCase()}\n';
    }
    if (waterNeeded != null) {
      notificationBody += '💧 Water: $waterNeeded\n';
    }
    if (condition != null) {
      notificationBody += '🩺 Condition: $condition\n';
    }
    notificationBody += '⏰ Time: ${_formatTime(scheduledTime)}';

    if (notificationBody.trim().isEmpty) {
      notificationBody = cardData['body'] ?? 'Time to care for your plant!';
    }

    String bigTextStyle = '';
    if (reminderType == 'watering') {
      bigTextStyle = '💧 WATERING REMINDER\n\n$plantName needs attention.\n\n$notificationBody';
    } else if (reminderType == 'fertilizing') {
      bigTextStyle = '🌱 FERTILIZER REMINDER\n\nTime to fertilize $plantName.\n\n$notificationBody';
    } else if (reminderType == 'pruning') {
      bigTextStyle = '✂️ PRUNING REMINDER\n\n$plantName needs pruning.\n\n$notificationBody';
    } else {
      bigTextStyle = '$emoji PLANT CARE REMINDER\n\n$title\n\n$notificationBody';
    }

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'task_reminder_channel',
      'Plant Care Reminders',
      channelDescription: 'Detailed plant care reminders',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(
        bigTextStyle,
        htmlFormatBigText: false,
        contentTitle: '🌿 $title',
        summaryText: plantName,
      ),
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _localNotifications.show(
      cardData['taskId'].hashCode,
      '🌿 $title',
      notificationBody,
      details,
      payload: 'reminders|${cardData['taskId']}',
    );

    print('✅ Local notification shown for: $title');
  }

  static Future<void> _sendRichEmailReminder({
    required String toEmail,
    required Map<String, dynamic> cardData,
  }) async {
    try {
      String username = 'fareehan506@gmail.com';
      String password = 'mwvm bcwh ldnz arcy';

      print('📧 Sending email from: $username to: $toEmail');

      final smtpServer = smtp.gmail(username, password);

      final title = cardData['title'];
      final plantName = cardData['plantName'];
      final emoji = cardData['emoji'];
      final reminderType = cardData['reminderType'];
      final waterNeeded = cardData['waterNeeded'];
      final condition = cardData['condition'];
      final taskId = cardData['taskId'];
      final scheduledTime = DateTime.parse(cardData['scheduledTime']);

      String formattedTime = _formatTime(scheduledTime);
      String formattedDate = _formatDate(scheduledTime);

      String additionalInfo = '';

      if (waterNeeded != null && waterNeeded.isNotEmpty) {
        additionalInfo += """
          <div style="background: #e3f2fd; padding: 10px 15px; border-radius: 10px; margin: 10px 0;">
            <p style="margin: 0; color: #1565c0;">💧 <strong>Watering Schedule:</strong> $waterNeeded</p>
          </div>
        """;
      }

      if (condition != null && condition.isNotEmpty) {
        additionalInfo += """
          <div style="background: #fff3e0; padding: 10px 15px; border-radius: 10px; margin: 10px 0;">
            <p style="margin: 0; color: #e65100;">🌿 <strong>Plant Condition:</strong> $condition</p>
          </div>
        """;
      }

      String headerColor = '#2e7d32';
      String headerIcon = '🌱';

      if (reminderType == 'watering') {
        headerColor = '#1565c0';
        headerIcon = '💧';
      } else if (reminderType == 'fertilizing') {
        headerColor = '#ef6c00';
        headerIcon = '🌱';
      } else if (reminderType == 'pruning') {
        headerColor = '#5d4037';
        headerIcon = '✂️';
      }

      final message = mailer.Message()
        ..from = mailer.Address(username, 'GreenGuard Plant Care')
        ..recipients.add(toEmail)
        ..subject = '🌿 Plant Care Reminder: $title'
        ..html = """
          <!DOCTYPE html>
          <html>
          <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
          </head>
          <body style="margin: 0; padding: 20px; font-family: 'Segoe UI', Arial, sans-serif; background: linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%);">
            <div style="max-width: 550px; margin: 0 auto; background: white; border-radius: 24px; overflow: hidden; box-shadow: 0 10px 30px rgba(0,0,0,0.1);">
              
              <div style="background: linear-gradient(135deg, $headerColor 0%, ${headerColor}cc 100%); padding: 30px 20px; text-align: center;">
                <div style="font-size: 50px; margin-bottom: 10px;">$emoji</div>
                <h1 style="color: white; margin: 0; font-size: 24px; font-weight: 600;">$title</h1>
                <p style="color: rgba(255,255,255,0.9); margin: 5px 0 0 0; font-size: 14px;">${reminderType?.toUpperCase() ?? 'REMINDER'}</p>
              </div>
              
              <div style="padding: 25px;">
                <div style="background: #f5f5f5; border-radius: 16px; padding: 20px; margin-bottom: 20px; border-left: 4px solid $headerColor;">
                  <h2 style="margin: 0 0 8px 0; color: #333; font-size: 18px;">🪴 $plantName</h2>
                  <p style="margin: 5px 0; color: #666; font-size: 14px;">⏰ Time: <strong>$formattedTime</strong></p>
                  <p style="margin: 5px 0; color: #666; font-size: 14px;">📅 Date: <strong>$formattedDate</strong></p>
                </div>
                
                $additionalInfo
                
                <div style="background: #e8f5e9; border-radius: 16px; padding: 20px; margin: 20px 0;">
                  <h3 style="margin: 0 0 10px 0; color: #2e7d32; font-size: 16px;">📋 Care Instructions</h3>
                  <ul style="margin: 0; padding-left: 20px; color: #555;">
                    <li style="margin: 5px 0;">✅ Open GreenGuard app to mark this task as complete</li>
                    <li style="margin: 5px 0;">✅ Track your plant's progress over time</li>
                    <li style="margin: 5px 0;">✅ Set recurring reminders for regular care</li>
                  </ul>
                </div>
                
                <div style="text-align: center; margin: 25px 0;">
                  <div style="display: inline-block; background: $headerColor; color: white; padding: 14px 32px; border-radius: 30px; font-weight: bold; font-size: 16px;">
                    📱 Open GreenGuard
                  </div>
                </div>
                
                <div style="background: #fafafa; padding: 10px 15px; border-radius: 12px; margin-top: 15px;">
                  <p style="margin: 0; color: #888; font-size: 11px;">
                    <strong>Reference:</strong> ${taskId.substring(0, 8)}<br>
                    This is an automated reminder from GreenGuard Plant Care Assistant
                  </p>
                </div>
              </div>
              
              <div style="background: #f0f0f0; padding: 15px; text-align: center; border-top: 1px solid #e0e0e0;">
                <p style="margin: 0; color: #888; font-size: 12px;">
                  💚 Keep your plants healthy & happy!<br>
                  <span style="font-size: 10px;">GreenGuard - Your Plant Care Companion</span>
                </p>
              </div>
            </div>
          </body>
          </html>
        """;

      await mailer.send(message, smtpServer);
      print('✅ Email sent successfully to: $toEmail');
    } catch (e) {
      print('❌ Email error: $e');
    }
  }

  static Future<void> cancelTaskReminder(String taskId) async {
    // Cancel notification timer
    if (_notificationTimers.containsKey(taskId)) {
      _notificationTimers[taskId]?.cancel();
      _notificationTimers.remove(taskId);
      print('❌ Notification timer cancelled for: $taskId');
    }

    // Cancel email timer
    if (_emailTimers.containsKey(taskId)) {
      _emailTimers[taskId]?.cancel();
      _emailTimers.remove(taskId);
      print('❌ Email timer cancelled for: $taskId');
    }

    // Cancel any pending local notification
    await _localNotifications.cancel(taskId.hashCode);
    print('❌ Local notification cancelled for: $taskId');
  }

  static Future<void> cancelAllReminders() async {
    // Cancel all notification timers
    for (var timer in _notificationTimers.values) {
      timer.cancel();
    }
    _notificationTimers.clear();

    // Cancel all email timers
    for (var timer in _emailTimers.values) {
      timer.cancel();
    }
    _emailTimers.clear();

    // Cancel all local notifications
    await _localNotifications.cancelAll();
    print('✅ All reminders cancelled');
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
    String? screen,
    String? taskId,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'instant_notification_channel',
      'Instant Updates',
      channelDescription: 'Real-time app notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: '${screen ?? 'reminders'}|${taskId ?? ''}',
    );

    print('✅ Instant notification shown: "$title"');
  }

  static Future<void> testReminder(String userEmail) async {
    final testTime = DateTime.now().add(const Duration(seconds: 30));

    print('\n═══════════════════════════════════════════════════');
    print('🧪 TEST REMINDER');
    print('   Time: ${_formatTime(testTime)}');
    print('   Email & Local notification will trigger');
    print('═══════════════════════════════════════════════════\n');

    await scheduleTaskReminder(
      taskId: 'test_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Water Your Peace Lily',
      body: 'Peace Lily needs watering today',
      scheduledTime: testTime,
      userEmail: userEmail,
      plantName: 'Peace Lily',
      emoji: '💧',
      reminderType: 'watering',
      waterNeeded: 'Medium - Soil is slightly dry',
      condition: 'Healthy, needs water',
      colorValue: 0xFF1565C0,
    );
  }

  static String _formatTime(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    hour12 = hour12 == 0 ? 12 : hour12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String _formatDateTime(DateTime dt) {
    return '${_formatDate(dt)} at ${_formatTime(dt)}';
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📱 Background message received: ${message.messageId}');
}