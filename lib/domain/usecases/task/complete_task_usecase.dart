// lib/domain/usecases/task/complete_task_usecase.dart

import '../../repositories/i_task_repository.dart';

class CompleteTaskUseCase {
  final ITaskRepository repository;

  CompleteTaskUseCase(this.repository);

  Future<void> call(String id) async {
    await repository.complete(id);
  }
}