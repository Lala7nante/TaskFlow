// lib/domain/usecases/category/create_category_usecase.dart

import '../../entities/category.dart';
import '../../repositories/i_category_repository.dart';

class CreateCategoryUseCase {
  final ICategoryRepository repository;

  CreateCategoryUseCase(this.repository);

  Future<void> call(Category category) async {
    await repository.add(category);
  }
}