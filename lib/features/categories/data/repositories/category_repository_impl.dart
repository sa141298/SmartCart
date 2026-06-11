import 'dart:ui' show Color;

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/core/error/exceptions.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/categories/data/datasources/category_local_datasource.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/domain/repositories/category_repository.dart';

@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDatasource _ds;
  CategoryRepositoryImpl(this._ds);


  @override
  Future<List<CategoryEntity>> getAll() async {
    try {
      await _ensureSeeded();
      final rows = await _ds.getAll();
      return rows.map((r) => r.toEntity()).toList();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<List<CategoryEntity>> watchAll() {
    return _ds.watchAll().asyncMap((rows) async {
      await _ensureSeeded();
      final all = await _ds.getAll();
      return all.map((r) => r.toEntity()).toList();
    });
  }

  @override
  Future<CategoryEntity?> getById(int id) async {
    final row = await _ds.getById(id);
    return row?.toEntity();
  }

  @override
  Future<CategoryEntity?> getByName(String name) async {
    await _ensureSeeded();
    final row = await _ds.getByName(name);
    return row?.toEntity();
  }

  @override
  Future<int> create(CategoryEntity category) async {
    try {
      return _ds.insert(category.toCompanion());
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> update(CategoryEntity category) async {
    try {
      await _ds.update(category.toCompanion());
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _ds.delete(id);
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Future<void> seedDefaults() async {
    final count = await _ds.count();
    if (count > 0) return;

    int c(Color color) => color.toARGB32();
    final defaults = [
      ('meat', 'Carnes', c(AppColors.catMeat), 1),
      ('dairy', 'Lácteos', c(AppColors.catDairy), 2),
      ('grains', 'Granos y cereales', c(AppColors.catGrains), 3),
      ('cleaning', 'Limpieza', c(AppColors.catCleaning), 4),
      ('fruits', 'Frutas y verduras', c(AppColors.catFruits), 5),
      ('personal', 'Cuidado personal', c(AppColors.catPersonal), 6),
      ('other', 'Otros', c(AppColors.catOther), 99),
    ];

    for (final (name, displayName, color, order) in defaults) {
      await _ds.insert(
        CategoriesCompanion(
          id: const Value.absent(),
          name: Value(name),
          displayName: Value(displayName),
          colorValue: Value(color),
          sortOrder: Value(order),
        ),
      );
    }
  }

  Future<void> _ensureSeeded() async {
    final count = await _ds.count();
    if (count == 0) await seedDefaults();
  }
}
