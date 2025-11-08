import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:typed_data';
import '../models/partnership.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    // Configure TTS for "waaaaaa" sound
    await _configureTts();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// Configure Text-to-Speech for "waaaaaa" sound
  Future<void> _configureTts() async {
    try {
      // ENGLISH ONLY - Configure TTS settings
      await _tts.awaitSpeakCompletion(true); // Wait for speech to complete
      await _tts.setLanguage("en-US"); // English (United States)
      await _tts.setSpeechRate(0.3); // Speed: 0.0 (very slow) to 1.0 (fast) - Set to 0.3 for slower speech
      await _tts.setVolume(1.0); // Volume: 0.0 to 1.0
      await _tts.setPitch(1.0); // Pitch: 0.5 (low) to 2.0 (high)
      
      // Set handlers
      _tts.setCompletionHandler(() {
        print("✅ Speech completed!");
      });
      
      _tts.setErrorHandler((msg) {
        print("❌ TTS Error: $msg");
      });
      
      print("🔊 TTS configured for English");
    } catch (e) {
      print("❌ Error configuring TTS: $e");
    }
  }

  /// Play the custom TTS sound
  /// CHANGE THE TEXT HERE - Only English supported
  Future<void> _playWaaaaSound() async {
    try {
      print("🎵 Playing TTS sound...");
      
      // ===== CUSTOMIZE THIS TEXT (English only) =====
      String textToSpeak = "Notification TTS";
      // Examples you can use:
      // String textToSpeak = "New notification received";
      // String textToSpeak = "Alert! Alert! Alert!";
      // String textToSpeak = "Attention please";
      // ================================================
      
      await _tts.speak(textToSpeak);
      print("✅ Speaking: $textToSpeak");
    } catch (e) {
      print("❌ Error playing TTS: $e");
    }
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
    // You can add navigation logic here
  }

  /// Show immediate notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    // Play "waaaaaa" sound first
    await _playWaaaaSound();

    // Vibration pattern: [delay, vibrate, delay, vibrate, ...]
    // This creates a "waaaaa" vibration pattern
    final vibrationPattern = Int64List.fromList([0, 200, 100, 300, 100, 400]);

    final androidDetails = AndroidNotificationDetails(
      'partnership_channel',
      'Partnership Notifications',
      channelDescription: 'Notifications for partnership updates',
      importance: Importance.max,
      priority: Priority.max,
      showWhen: true,
      enableVibration: true,
      vibrationPattern: vibrationPattern,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  /// Schedule notification for future
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'partnership_reminders',
      'Partnership Reminders',
      channelDescription: 'Scheduled reminders for partnerships',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Notify about new partnership
  Future<void> notifyPartnershipCreated(Partnership partnership) async {
    // Use timestamp % max_int32 to ensure it fits in 32-bit integer
    final int notificationId = (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt();
    
    await showNotification(
      id: notificationId,
      title: '✅ New Partnership Created',
      body: '${partnership.partnerName} - ${partnership.partnerType}',
      payload: partnership.id != null ? 'partnership_${partnership.id}' : null,
    );
  }

  /// Notify about partnership status change
  Future<void> notifyPartnershipStatusChanged(
    Partnership partnership,
    String oldStatus,
  ) async {
    // Use timestamp % max_int32 to ensure it fits in 32-bit integer
    final int notificationId = (DateTime.now().millisecondsSinceEpoch % 2147483647).toInt();
    
    await showNotification(
      id: notificationId,
      title: '🔄 Partnership Status Updated',
      body: '${partnership.partnerName}: $oldStatus → ${partnership.status}',
      payload: partnership.id != null ? 'partnership_${partnership.id}' : null,
    );
  }

  /// Remind about pending partnership
  Future<void> schedulePendingPartnershipReminder(Partnership partnership) async {
    if (partnership.status.toLowerCase() != 'pending') return;

    // Schedule reminder for 7 days from now
    final reminderDate = DateTime.now().add(const Duration(days: 7));

    await scheduleNotification(
      id: (partnership.id ?? 0) + 10000,
      title: '⏰ Pending Partnership Reminder',
      body: 'Follow up on ${partnership.partnerName}',
      scheduledDate: reminderDate,
      payload: 'partnership_${partnership.id}',
    );
  }

  /// Check for partnerships expiring soon and notify
  Future<void> checkExpiringPartnerships(List<Partnership> partnerships) async {
    final now = DateTime.now();
    final in30Days = now.add(const Duration(days: 30));

    for (var partnership in partnerships) {
      if (partnership.status.toLowerCase() == 'active') {
        try {
          final createdDate = DateTime.parse(partnership.createdAt);
          final oneYearLater = createdDate.add(const Duration(days: 365));

          // If partnership will expire in next 30 days
          if (oneYearLater.isAfter(now) && oneYearLater.isBefore(in30Days)) {
            await showNotification(
              id: (partnership.id ?? 0) + 20000,
              title: '⚠️ Partnership Expiring Soon',
              body:
                  '${partnership.partnerName} expires on ${DateFormat('MMM dd, yyyy').format(oneYearLater)}',
              payload: 'partnership_${partnership.id}',
            );
          }
        } catch (e) {
          print('Error checking expiry for partnership ${partnership.id}: $e');
        }
      }
    }
  }

  /// Daily reminder for pending partnerships
  Future<void> scheduleDailyPendingReminder() async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final scheduledTime = DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      9, // 9 AM
      0,
    );

    await scheduleNotification(
      id: 999999,
      title: '📋 Daily Partnership Review',
      body: 'Review your pending partnerships today',
      scheduledDate: scheduledTime,
      payload: 'daily_reminder',
    );
  }
}
