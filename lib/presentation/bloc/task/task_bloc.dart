// lib/presentation/bloc/task/task_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'task_event.dart';
import 'task_state.dart';
import '../../../domain/usecases/task/create_task_usecase.dart';
import '../../../domain/usecases/task/update_task_usecase.dart';
import '../../../domain/usecases/task/delete_task_usecase.dart';
import '../../../domain/usecases/task/get_all_tasks_usecase.dart';
import '../../../domain/usecases/task/get_task_by_id_usecase.dart';
import '../../../domain/usecases/task/complete_task_usecase.dart';
import '../../../domain/usecases/task/filter_tasks_usecase.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final CreateTaskUseCase createTask;
  final UpdateTaskUseCase updateTask;
  final DeleteTaskUseCase deleteTask;
  final GetAllTasksUseCase getAllTasks;
  final GetTaskByIdUseCase getTaskById;
  final CompleteTaskUseCase completeTask;
  final FilterTasksUseCase filterTasks;

  TaskBloc({
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
    required this.getAllTasks,
    required this.getTaskById,
    required this.completeTask,
    required this.filterTasks,
  }) : super(const TaskInitial()) {
    on<LoadAllTasksEvent>(_onLoadAllTasks);
    on<LoadTaskByIdEvent>(_onLoadTaskById);
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<CompleteTaskEvent>(_onCompleteTask);
    on<FilterTasksByPriorityEvent>(_onFilterTasksByPriority);
  }

  Future<void> _onLoadAllTasks(
      LoadAllTasksEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      final tasks = await getAllTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onLoadTaskById(
      LoadTaskByIdEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      final task = await getTaskById(event.id);
      if (task != null) {
        emit(TaskDetailLoaded(task));
      } else {
        emit(const TaskError('Tâche introuvable'));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCreateTask(
      CreateTaskEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      await createTask(event.task);
      final tasks = await getAllTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateTask(
      UpdateTaskEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      await updateTask(event.task);
      final tasks = await getAllTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(
      DeleteTaskEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      await deleteTask(event.id);
      final tasks = await getAllTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCompleteTask(
      CompleteTaskEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      await completeTask(event.id);
      final tasks = await getAllTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onFilterTasksByPriority(
      FilterTasksByPriorityEvent event,
      Emitter<TaskState> emit,
      ) async {
    emit(const TaskLoading());
    try {
      final tasks = await filterTasks(event.priority);
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }
}