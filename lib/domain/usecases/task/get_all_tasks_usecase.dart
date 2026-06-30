// lib/domain/usecases/task/get_all_tasks_usecase.dart

import '../../entities/task.dart';
import '../../repositories/i_task_repository.dart';

class GetAllTasksUseCase {
  final ITaskRepository repository;

  GetAllTasksUseCase(this.repository);

  Future<List<Task>> call() async {
    return await repository.getAll();
  }
}