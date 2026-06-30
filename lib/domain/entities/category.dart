// lib/domain/entities/category.dart

import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String colorHex;
  final String icon;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.icon,
    required this.createdAt,
  });

  Category copyWith({
    String? id,
    String? name,
    String? colorHex,
    String? icon,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, colorHex, icon, createdAt];
}