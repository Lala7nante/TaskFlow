import '../entities/task.dart';
import '../enums/priority.dart';

abstract class ITaskRepository {
  Future<List<Task>> getAll();
  Future<Task?> getById(String id);
  Future<void> add(Task task);
  Future<void> update(Task task);
  Future<void> delete(String id);
  Future<void> complete(String id);
  Future<List<Task>> filterByPriority(Priority priority);
}