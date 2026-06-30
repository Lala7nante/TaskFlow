// lib/data/repositories/category_repository_impl.dart

import '../../domain/entities/category.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../datasources/local/category_local_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements ICategoryRepository {
  final ICategoryLocalDataSource localDataSource;

  CategoryRepositoryImpl(this.localDataSource);

  @override
  Future<List<Category>> getAll() async {
    final models = await localDataSource.getAll();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<Category?> getById(String id) async {
    final model = await localDataSource.getById(id);
    return model?.toEntity();
  }

  @override
  Future<void> add(Category category) async {
    final model = CategoryModel.fromEntity(category);
    await localDataSource.add(model);
  }

  @override
  Future<void> update(Category category) async {
    final model = CategoryModel.fromEntity(category);
    await localDataSource.update(model);
  }

  @override
  Future<void> delete(String id) async {
    await localDataSource.delete(id);
  }
}