import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/services.dart';
import 'package:device_info_plus/device_info_plus.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<bool> requestNotificationPermissions() async {
  try {
    // Initialize timezones
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
    DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request permissions on Android 13+
    final bool? result = await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return result ?? false;
  } catch (e) {
    print('Error requesting notification permissions: $e');
    return false;
  }
}

Future<void> scheduleDailyReminderNotification({
  required int id,
  required String title,
  required String body,
  required int hour,
  required int minute,
}) async {
  try {
    final tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);

    // Try to schedule with exact alarm first
    await _scheduleExactNotification(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
    );

    print('Notification scheduled for ${scheduledDate.toString()}');
  } on PlatformException catch (e) {
    if (e.code == 'exact_alarms_not_permitted') {
      print('Exact alarms not permitted, falling back to approximate scheduling');
      await _scheduleApproximateNotification(
        id: id,
        title: title,
        body: body,
        hour: hour,
        minute: minute,
      );
    } else {
      print('Error scheduling notification: $e');
      rethrow;
    }
  } catch (e) {
    print('Error scheduling notification: $e');
    // Fallback to approximate scheduling
    await _scheduleApproximateNotification(
      id: id,
      title: title,
      body: body,
      hour: hour,
      minute: minute,
    );
  }
}

Future<void> _scheduleExactNotification({
  required int id,
  required String title,
  required String body,
  required tz.TZDateTime scheduledDate,
}) async {
  await flutterLocalNotificationsPlugin.zonedSchedule(
    id,
    title,
    body,
    scheduledDate,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder',
        'Daily Reminder',
        channelDescription: 'Daily reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        sound: 'default',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    ),
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
    UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

Future<void> _scheduleApproximateNotification({
  required int id,
  required String title,
  required String body,
  required int hour,
  required int minute,
}) async {
  try {
    final tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminder',
          channelDescription: 'Daily reminder notifications',
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    print('Approximate notification scheduled for ${scheduledDate.toString()}');
  } catch (e) {
    print('Error scheduling approximate notification: $e');
  }
}

tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
  final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
  tz.TZDateTime scheduledDate =
  tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
  }

  return scheduledDate;
}

Future<void> cancelAllNotifications() async {
  await flutterLocalNotificationsPlugin.cancelAll();
}

// Helper function to check if we're on Android 12+ where exact alarms require permission
Future<bool> isAndroid12OrHigher() async {
  try {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.version.sdkInt >= 31; // Android 12 is SDK 31
  } catch (e) {
    print('Error checking Android version: $e');
    return false;
  }
}