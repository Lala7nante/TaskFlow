// lib/domain/usecases/task/get_task_by_id_usecase.dart

import '../../entities/task.dart';
import '../../repositories/i_task_repository.dart';

class GetTaskByIdUseCase {
  final ITaskRepository repository;

  GetTaskByIdUseCase(this.repository);

  Future<Task?> call(String id) async {
    return await repository.getById(id);
  }
}