// lib/data/models/reminder_model.dart

import 'package:isar/isar.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/enums/reminder_type.dart';

part 'reminder_model.g.dart';

@collection
class ReminderModel {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  late String id;
  late String taskId;
  late DateTime reminderTime;
  late String type;
  late bool isActive;

  ReminderModel();

  factory ReminderModel.fromEntity(Reminder reminder) {
    return ReminderModel()
      ..id = reminder.id
      ..taskId = reminder.taskId
      ..reminderTime = reminder.reminderTime
      ..type = reminder.type.name
      ..isActive = reminder.isActive;
  }

  Reminder toEntity() {
    return Reminder(
      id: id,
      taskId: taskId,
      reminderTime: reminderTime,
      type: ReminderType.values.firstWhere((e) => e.name == type),
      isActive: isActive,
    );
  }
}