// lib/data/datasources/local/category_local_datasource.dart

import 'package:isar/isar.dart';
import '../../models/category_model.dart';

abstract class ICategoryLocalDataSource {
  Future<List<CategoryModel>> getAll();
  Future<CategoryModel?> getById(String id);
  Future<void> add(CategoryModel category);
  Future<void> update(CategoryModel category);
  Future<void> delete(String id);
}

class CategoryLocalDataSource implements ICategoryLocalDataSource {
  final Isar isar;

  CategoryLocalDataSource(this.isar);

  @override
  Future<List<CategoryModel>> getAll() async {
    return await isar.categoryModels.where().findAll();
  }

  @override
  Future<CategoryModel?> getById(String id) async {
    return await isar.categoryModels.filter().idEqualTo(id).findFirst();
  }

  @override
  Future<void> add(CategoryModel category) async {
    await isar.writeTxn(() async {
      await isar.categoryModels.put(category);
    });
  }

  @override
  Future<void> update(CategoryModel category) async {
    await isar.writeTxn(() async {
      await isar.categoryModels.put(category);
    });
  }

  @override
  Future<void> delete(String id) async {
    await isar.writeTxn(() async {
      final category =
      await isar.categoryModels.filter().idEqualTo(id).findFirst();
      if (category != null) {
        await isar.categoryModels.delete(category.isarId);
      }
    });
  }
}