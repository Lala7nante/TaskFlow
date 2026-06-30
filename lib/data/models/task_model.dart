// lib/data/models/task_model.dart

import 'package:isar/isar.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/priority.dart';

part 'task_model.g.dart';

@collection
class TaskModel {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  late String id;
  late String title;
  late String description;
  late String priority;
  late DateTime dueDate;
  late bool isCompleted;
  late String categoryId;
  late DateTime createdAt;

  TaskModel();

  factory TaskModel.fromEntity(Task task) {
    return TaskModel()
      ..id = task.id
      ..title = task.title
      ..description = task.description
      ..priority = task.priority.name
      ..dueDate = task.dueDate
      ..isCompleted = task.isCompleted
      ..categoryId = task.categoryId
      ..createdAt = task.createdAt;
  }

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      description: description,
      priority: Priority.values.firstWhere((e) => e.name == priority),
      dueDate: dueDate,
      isCompleted: isCompleted,
      categoryId: categoryId,
      createdAt: createdAt,
    );
  }
}