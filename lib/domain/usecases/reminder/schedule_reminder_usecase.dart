// lib/domain/usecases/reminder/schedule_reminder_usecase.dart

import '../../entities/reminder.dart';
import '../../repositories/i_notification_service.dart';

class ScheduleReminderUseCase {
  final INotificationService notificationService;

  ScheduleReminderUseCase(this.notificationService);

  Future<void> call(Reminder reminder) async {
    await notificationService.scheduleNotification(reminder);
  }
}