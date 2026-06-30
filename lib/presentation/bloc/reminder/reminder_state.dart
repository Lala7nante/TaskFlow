// lib/presentation/bloc/reminder/reminder_state.dart

import 'package:equatable/equatable.dart';

abstract class ReminderState extends Equatable {
  const ReminderState();

  @override
  List<Object?> get props => [];
}

class ReminderInitial extends ReminderState {
  const ReminderInitial();
}

class ReminderLoading extends ReminderState {
  const ReminderLoading();
}

class ReminderScheduled extends ReminderState {
  final String reminderId;
  const ReminderScheduled(this.reminderId);

  @override
  List<Object?> get props => [reminderId];
}

class ReminderCancelled extends ReminderState {
  final String reminderId;
  const ReminderCancelled(this.reminderId);

  @override
  List<Object?> get props => [reminderId];
}

class AllRemindersCancelled extends ReminderState {
  const AllRemindersCancelled();
}

class NotificationPermissionGranted extends ReminderState {
  const NotificationPermissionGranted();
}

class NotificationPermissionDenied extends ReminderState {
  const NotificationPermissionDenied();
}

class ReminderError extends ReminderState {
  final String message;
  const ReminderError(this.message);

  @override
  List<Object?> get props => [message];
}