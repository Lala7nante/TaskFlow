// lib/domain/entities/reminder.dart

import 'package:equatable/equatable.dart';
import '../enums/reminder_type.dart';

class Reminder extends Equatable {
  final String id;
  final String taskId;
  final DateTime reminderTime;
  final ReminderType type;
  final bool isActive;

  const Reminder({
    required this.id,
    required this.taskId,
    required this.reminderTime,
    required this.type,
    this.isActive = true,
  });

  Reminder copyWith({
    String? id,
    String? taskId,
    DateTime? reminderTime,
    ReminderType? type,
    bool? isActive,
  }) {
    return Reminder(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      reminderTime: reminderTime ?? this.reminderTime,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, taskId, reminderTime, type, isActive];
}