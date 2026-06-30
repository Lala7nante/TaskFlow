import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/reminder.dart';
import '../../domain/repositories/i_notification_service.dart';

class NotificationServiceImpl implements INotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin;

  NotificationServiceImpl(this.notificationsPlugin);

  @override
  Future<bool> requestPermission() async {
    final android = notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    final ios = notificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await android?.requestNotificationsPermission() ?? false;

    final iosGranted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    ) ??
        false;

    return androidGranted || iosGranted;
  }

  @override
  Future<void> scheduleNotification(Reminder reminder) async {
    const androidDetails = AndroidNotificationDetails(
      'taskflow_channel',
      'TaskFlow Notifications',
      channelDescription: 'Notifications pour les rappels de tâches',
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

    await notificationsPlugin.zonedSchedule(
      reminder.id.hashCode,
      'Rappel de tâche',
      'Vous avez une tâche à effectuer',
      tz.TZDateTime.from(reminder.reminderTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      payload: reminder.taskId,
    );
  }

  @override
  Future<void> cancelNotification(String reminderId) async {
    await notificationsPlugin.cancel(reminderId.hashCode);
  }

  @override
  Future<void> cancelAllNotifications() async {
    await notificationsPlugin.cancelAll();
  }
}