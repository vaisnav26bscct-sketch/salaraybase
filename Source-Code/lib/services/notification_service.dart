import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Handles local notification initialization and reminder alerts.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (error) {
      debugPrint('NotificationService init skipped: $error');
    }
  }

  Future<void> showReminderAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_initialized || kIsWeb) return;
    const androidDetails = AndroidNotificationDetails(
      'salarybase_reminders',
      'SalaryBase Reminders',
      channelDescription:
          'Alerts for interviews, salary discussions, and offer deadlines.',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(id, title, body, details);
  }

  Future<void> cancelReminder(int id) async {
    if (!_initialized || kIsWeb) return;
    await _plugin.cancel(id);
  }
}
