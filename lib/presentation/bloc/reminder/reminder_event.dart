// lib/presentation/bloc/reminder/reminder_event.dart

import 'package:equatable/equatable.dart';
import '../../../domain/entities/reminder.dart';

abstract class ReminderEvent extends Equatable {
  const ReminderEvent();

  @override
  List<Object?> get props => [];
}

class ScheduleReminderEvent extends ReminderEvent {
  final Reminder reminder;
  const ScheduleReminderEvent(this.reminder);

  @override
  List<Object?> get props => [reminder];
}

class CancelReminderEvent extends ReminderEvent {
  final String reminderId;
  const CancelReminderEvent(this.reminderId);

  @override
  List<Object?> get props => [reminderId];
}

class CancelAllRemindersEvent extends ReminderEvent {
  const CancelAllRemindersEvent();
}

class RequestNotificationPermissionEvent extends ReminderEvent {
  const RequestNotificationPermissionEvent();
}