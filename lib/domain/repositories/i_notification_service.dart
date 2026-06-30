// lib/domain/repositories/i_notification_service.dart

import '../entities/reminder.dart';

abstract class INotificationService {
  Future<void> scheduleNotification(Reminder reminder);
  Future<void> cancelNotification(String reminderId);
  Future<void> cancelAllNotifications();
  Future<bool> requestPermission();
}