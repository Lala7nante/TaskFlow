// lib/domain/usecases/reminder/cancel_reminder_usecase.dart

import '../../repositories/i_notification_service.dart';

class CancelReminderUseCase {
  final INotificationService notificationService;

  CancelReminderUseCase(this.notificationService);

  Future<void> call(String reminderId) async {
    await notificationService.cancelNotification(reminderId);
  }
}