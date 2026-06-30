// lib/domain/usecases/category/get_categories_usecase.dart

import '../../entities/category.dart';
import '../../repositories/i_category_repository.dart';

class GetCategoriesUseCase {
  final ICategoryRepository repository;

  GetCategoriesUseCase(this.repository);

  Future<List<Category>> call() async {
    return await repository.getAll();
  }
}