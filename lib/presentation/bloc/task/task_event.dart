// lib/presentation/bloc/task/task_event.dart

import 'package:equatable/equatable.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/enums/priority.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllTasksEvent extends TaskEvent {
  const LoadAllTasksEvent();
}

class LoadTaskByIdEvent extends TaskEvent {
  final String id;
  const LoadTaskByIdEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateTaskEvent extends TaskEvent {
  final Task task;
  const CreateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends TaskEvent {
  final Task task;
  const UpdateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTaskEvent extends TaskEvent {
  final String id;
  const DeleteTaskEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CompleteTaskEvent extends TaskEvent {
  final String id;
  const CompleteTaskEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterTasksByPriorityEvent extends TaskEvent {
  final Priority priority;
  const FilterTasksByPriorityEvent(this.priority);

  @override
  List<Object?> get props => [priority];
}