// lib/domain/usecases/task/update_task_usecase.dart

import '../../entities/task.dart';
import '../../repositories/i_task_repository.dart';

class UpdateTaskUseCase {
  final ITaskRepository repository;

  UpdateTaskUseCase(this.repository);

  Future<void> call(Task task) async {
    await repository.update(task);
  }
}