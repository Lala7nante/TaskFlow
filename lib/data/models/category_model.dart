// lib/data/models/category_model.dart

import 'package:isar/isar.dart';
import '../../domain/entities/category.dart';

part 'category_model.g.dart';

@collection
class CategoryModel {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  late String id;
  late String name;
  late String colorHex;
  late String icon;
  late DateTime createdAt;

  CategoryModel();

  factory CategoryModel.fromEntity(Category category) {
    return CategoryModel()
      ..id = category.id
      ..name = category.name
      ..colorHex = category.colorHex
      ..icon = category.icon
      ..createdAt = category.createdAt;
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      colorHex: colorHex,
      icon: icon,
      createdAt: createdAt,
    );
  }
}