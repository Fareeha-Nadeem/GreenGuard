import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'notification_service.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart' as smtp;

class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isProcessing = false;

  // Start listening to network changes
  void startListening() {
    _subscription = _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      // Check if any connection is available
      final bool isConnected = results.any((result) => result != ConnectivityResult.none);

      if (isConnected) {
        print('🌐 Internet connected! Checking for pending reminders...');
        _checkAndSendPendingReminders();
      } else {
        print('🌐 No internet connection');
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }

  // Check and send all pending reminders
  Future<void> _checkAndSendPendingReminders() async {
    if (_isProcessing) {
      print('⏳ Already processing reminders, skipping...');
      return;
    }

    _isProcessing = true;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('⚠️ No user logged in');
        _isProcessing = false;
        return;
      }

      final now = DateTime.now();
      final nowTimestamp = Timestamp.fromDate(now);

      // Get all pending reminders (both past and future)
      final pendingReminders = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('reminders')
          .where('isCompleted', isEqualTo: false)
          .orderBy('dateTime')
          .get();

      print('📋 Found ${pendingReminders.docs.length} pending reminders');

      for (var doc in pendingReminders.docs) {
        final data = doc.data();
        final reminderTime = (data['dateTime'] as Timestamp).toDate();

        if (reminderTime.isBefore(now) || reminderTime.isAtSameMomentAs(now)) {
          print('📧 Sending missed reminder: ${data['title']} (was due at $reminderTime)');

          // Send notification
          await NotificationService.showInstantNotification(
            title: '🌿 ${data['title'] ?? 'Plant Care Reminder'}',
            body: 'Time to care for ${data['plantName'] ?? 'your plant'}!',
            screen: 'reminders',
            taskId: doc.id,
          );

          // Send email using the correct method
          if (user.email != null && user.email!.isNotEmpty) {
            await _sendEmailReminder(
              toEmail: user.email!,
              plantName: data['plantName'] ?? 'Your Plant',
              taskTitle: data['title'] ?? 'Plant Care',
              scheduledTime: reminderTime,
              taskId: doc.id,
              emoji: data['emoji'],
              reminderType: data['type'],
              waterNeeded: data['waterNeeded'],
              condition: data['condition'],
            );
          }

          // Mark as completed
          await doc.reference.update({
            'isCompleted': true,
            'completedAt': FieldValue.serverTimestamp(),
            'sentAtNetOn': FieldValue.serverTimestamp(),
          });

          print('✅ Missed reminder sent: ${data['title']}');
        }
      }

      print('✅ Finished checking pending reminders');

    } catch (e) {
      print('❌ Error checking pending reminders: $e');
    } finally {
      _isProcessing = false;
    }
  }

  // Send email reminder (internal method)
  Future<void> _sendEmailReminder({
    required String toEmail,
    required String plantName,
    required String taskTitle,
    required DateTime scheduledTime,
    required String taskId,
    String? emoji,
    String? reminderType,
    String? waterNeeded,
    String? condition,
  }) async {
    try {
      await _sendEmailDirect(
        toEmail: toEmail,
        plantName: plantName,
        taskTitle: taskTitle,
        scheduledTime: scheduledTime,
        taskId: taskId,
        emoji: emoji,
        reminderType: reminderType,
        waterNeeded: waterNeeded,
        condition: condition,
      );
    } catch (e) {
      print('❌ Email error: $e');
    }
  }

  //  Direct email sending method
  Future<void> _sendEmailDirect({
    required String toEmail,
    required String plantName,
    required String taskTitle,
    required DateTime scheduledTime,
    required String taskId,
    String? emoji,
    String? reminderType,
    String? waterNeeded,
    String? condition,
  }) async {
    try {
      const String username = 'fareehan506@gmail.com';
      const String password = 'mwvm bcwh ldnz arcy';

      final smtpServer = smtp.gmail(username, password);
      final String formattedTime = _formatTime(scheduledTime);
      final String formattedDate = _formatDate(scheduledTime);
      final String displayEmoji = emoji ?? '🌿';

      // Build additional info section
      String additionalInfo = '';
      if (waterNeeded != null && waterNeeded.isNotEmpty) {
        additionalInfo += """
          <div style="background: #e3f2fd; padding: 10px 15px; border-radius: 10px; margin: 10px 0;">
            <p style="margin: 0; color: #1565c0;">💧 <strong>Water Needs:</strong> $waterNeeded</p>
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

      final message = mailer.Message()
        ..from = mailer.Address(username, 'GreenGuard 🌱')
        ..recipients.add(toEmail)
        ..subject = '$displayEmoji Plant Care Reminder: $taskTitle'
        ..html = """
          <div style="font-family: 'Segoe UI', Arial, sans-serif; padding: 20px; background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);">
            <div style="max-width: 550px; margin: 0 auto; background: white; padding: 30px; border-radius: 24px; box-shadow: 0 10px 30px rgba(0,0,0,0.1);">
              
              <div style="text-align: center; margin-bottom: 25px;">
                <div style="font-size: 48px;">$displayEmoji</div>
                <h2 style="color: #2e7d32; margin: 10px 0 5px 0;">GreenGuard Reminder</h2>
                <p style="color: #666; margin: 0;">Your plant care companion</p>
              </div>
              
              <div style="background: #f9f9f9; padding: 20px; border-radius: 16px; margin: 20px 0; border-left: 4px solid #2e7d32;">
                <p style="margin: 0 0 10px 0; font-size: 18px;">🌿 <strong>$taskTitle</strong></p>
                <p style="margin: 0 0 10px 0; font-size: 14px; color: #555;">🪴 Plant: <strong>$plantName</strong></p>
                <p style="margin: 0; font-size: 14px; color: #555;">⏰ Time: <strong>$formattedTime</strong></p>
                <p style="margin: 0; font-size: 14px; color: #555;">📅 Date: <strong>$formattedDate</strong></p>
              </div>
              
              $additionalInfo
              
              <div style="text-align: center; margin: 25px 0;">
                <div style="display: inline-block; background: #2e7d32; color: white; padding: 14px 32px; border-radius: 12px; font-weight: bold; font-size: 16px;">
                  📱 Open GreenGuard App
                </div>
              </div>
              
              <div style="text-align: center; padding-top: 20px; border-top: 1px solid #e0e0e0; margin-top: 20px;">
                <p style="color: #888; font-size: 12px; margin: 5px 0;">
                  💚 Keep your plants healthy & happy!<br>
                  <span style="font-size: 11px;">Task ID: $taskId</span>
                </p>
              </div>
            </div>
          </div>
        """;

      await mailer.send(message, smtpServer);
      print('✅ Email sent successfully!');

    } catch (e) {
      print('❌ Email error: $e');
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

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> checkNow() async {
    await _checkAndSendPendingReminders();
  }
}