// lib/domain/usecases/task/filter_tasks_usecase.dart

import '../../entities/task.dart';
import '../../repositories/i_task_repository.dart';
import '../../enums/priority.dart';

class FilterTasksUseCase {
  final ITaskRepository repository;

  FilterTasksUseCase(this.repository);

  Future<List<Task>> call(Priority priority) async {
    return await repository.filterByPriority(priority);
  }
}