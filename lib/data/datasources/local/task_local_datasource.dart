// lib/data/datasources/local/task_local_datasource.dart

import 'package:isar/isar.dart';
import '../../models/task_model.dart';
import '../../../domain/enums/priority.dart';

abstract class ITaskLocalDataSource {
  Future<List<TaskModel>> getAll();
  Future<TaskModel?> getById(String id);
  Future<void> add(TaskModel task);
  Future<void> update(TaskModel task);
  Future<void> delete(String id);
  Future<void> complete(String id);
  Future<List<TaskModel>> filterByPriority(Priority priority);
}

class TaskLocalDataSource implements ITaskLocalDataSource {
  final Isar isar;

  TaskLocalDataSource(this.isar);

  @override
  Future<List<TaskModel>> getAll() async {
    return await isar.taskModels.where().findAll();
  }

  @override
  Future<TaskModel?> getById(String id) async {
    return await isar.taskModels.filter().idEqualTo(id).findFirst();
  }

  @override
  Future<void> add(TaskModel task) async {
    await isar.writeTxn(() async {
      await isar.taskModels.put(task);
    });
  }

  @override
  Future<void> update(TaskModel task) async {
    await isar.writeTxn(() async {
      await isar.taskModels.put(task);
    });
  }

  @override
  Future<void> delete(String id) async {
    await isar.writeTxn(() async {
      final task = await isar.taskModels.filter().idEqualTo(id).findFirst();
      if (task != null) {
        await isar.taskModels.delete(task.isarId);
      }
    });
  }

  @override
  Future<void> complete(String id) async {
    await isar.writeTxn(() async {
      final task = await isar.taskModels.filter().idEqualTo(id).findFirst();
      if (task != null) {
        task.isCompleted = true;
        await isar.taskModels.put(task);
      }
    });
  }

  @override
  Future<List<TaskModel>> filterByPriority(Priority priority) async {
    return await isar.taskModels
        .filter()
        .priorityEqualTo(priority.name)
        .findAll();
  }
}