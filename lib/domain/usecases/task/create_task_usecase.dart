// lib/domain/usecases/task/create_task_usecase.dart

import '../../entities/task.dart';
import '../../repositories/i_task_repository.dart';

class CreateTaskUseCase {
  final ITaskRepository repository;

  CreateTaskUseCase(this.repository);

  Future<void> call(Task task) async {
    await repository.add(task);
  }
}