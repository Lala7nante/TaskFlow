// lib/data/repositories/task_repository_impl.dart

import '../../domain/entities/task.dart';
import '../../domain/enums/priority.dart';
import '../../domain/repositories/i_task_repository.dart';
import '../datasources/local/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements ITaskRepository {
  final ITaskLocalDataSource localDataSource;

  TaskRepositoryImpl(this.localDataSource);

  @override
  Future<List<Task>> getAll() async {
    final models = await localDataSource.getAll();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<Task?> getById(String id) async {
    final model = await localDataSource.getById(id);
    return model?.toEntity();
  }

  @override
  Future<void> add(Task task) async {
    final model = TaskModel.fromEntity(task);
    await localDataSource.add(model);
  }

  @override
  Future<void> update(Task task) async {
    final model = TaskModel.fromEntity(task);
    await localDataSource.update(model);
  }

  @override
  Future<void> delete(String id) async {
    await localDataSource.delete(id);
  }

  @override
  Future<void> complete(String id) async {
    await localDataSource.complete(id);
  }

  @override
  Future<List<Task>> filterByPriority(Priority priority) async {
    final models = await localDataSource.filterByPriority(priority);
    return models.map((e) => e.toEntity()).toList();
  }
}