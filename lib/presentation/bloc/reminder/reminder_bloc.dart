// lib/presentation/bloc/reminder/reminder_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';
import '../../../domain/usecases/reminder/schedule_reminder_usecase.dart';
import '../../../domain/usecases/reminder/cancel_reminder_usecase.dart';
import '../../../domain/repositories/i_notification_service.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ScheduleReminderUseCase scheduleReminder;
  final CancelReminderUseCase cancelReminder;
  final INotificationService notificationService;

  ReminderBloc({
    required this.scheduleReminder,
    required this.cancelReminder,
    required this.notificationService,
  }) : super(const ReminderInitial()) {
    on<ScheduleReminderEvent>(_onScheduleReminder);
    on<CancelReminderEvent>(_onCancelReminder);
    on<CancelAllRemindersEvent>(_onCancelAllReminders);
    on<RequestNotificationPermissionEvent>(_onRequestPermission);
  }

  Future<void> _onScheduleReminder(
      ScheduleReminderEvent event,
      Emitter<ReminderState> emit,
      ) async {
    emit(const ReminderLoading());
    try {
      await scheduleReminder(event.reminder);
      emit(ReminderScheduled(event.reminder.id));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onCancelReminder(
      CancelReminderEvent event,
      Emitter<ReminderState> emit,
      ) async {
    emit(const ReminderLoading());
    try {
      await cancelReminder(event.reminderId);
      emit(ReminderCancelled(event.reminderId));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onCancelAllReminders(
      CancelAllRemindersEvent event,
      Emitter<ReminderState> emit,
      ) async {
    emit(const ReminderLoading());
    try {
      await notificationService.cancelAllNotifications();
      emit(const AllRemindersCancelled());
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onRequestPermission(
      RequestNotificationPermissionEvent event,
      Emitter<ReminderState> emit,
      ) async {
    emit(const ReminderLoading());
    try {
      final granted = await notificationService.requestPermission();
      if (granted) {
        emit(const NotificationPermissionGranted());
      } else {
        emit(const NotificationPermissionDenied());
      }
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }
}