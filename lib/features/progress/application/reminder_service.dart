import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  static const int _notificationId = 90331;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    tz.initializeTimeZones();
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    await initialize();

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleDailyReminder(TimeOfDay time) async {
    await initialize();
    await requestPermissions();

    await _plugin.cancel(_notificationId);

    final next = _nextDailyUtcTime(time);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'study_reminder_channel',
        'Study reminders',
        channelDescription: 'Daily reminders to keep streak alive',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      _notificationId,
      'Keep your streak \u{1F525}',
      'Complete today\'s goal to keep your streak alive.',
      next,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'streak_reminder',
    );
  }

  Future<void> cancelReminder() async {
    await initialize();
    await _plugin.cancel(_notificationId);
  }

  tz.TZDateTime _nextDailyUtcTime(TimeOfDay time) {
    final nowLocal = DateTime.now();
    DateTime nextLocal = DateTime(
      nowLocal.year,
      nowLocal.month,
      nowLocal.day,
      time.hour,
      time.minute,
    );

    if (!nextLocal.isAfter(nowLocal)) {
      nextLocal = nextLocal.add(const Duration(days: 1));
    }

    final utc = nextLocal.toUtc();
    return tz.TZDateTime.from(utc, tz.UTC);
  }
}
