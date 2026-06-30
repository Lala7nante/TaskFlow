// lib/domain/usecases/task/delete_task_usecase.dart

import '../../repositories/i_task_repository.dart';

class DeleteTaskUseCase {
  final ITaskRepository repository;

  DeleteTaskUseCase(this.repository);

  Future<void> call(String id) async {
    await repository.delete(id);
  }
}