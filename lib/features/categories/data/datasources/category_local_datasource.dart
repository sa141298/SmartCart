import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/core/database/database.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart' as entity;

extension CategoryRowMapper on Category {
  entity.CategoryEntity toEntity() => entity.CategoryEntity(
        id: id,
        name: name,
        displayName: displayName,
        colorValue: colorValue,
        sortOrder: sortOrder,
      );
}

extension CategoryEntityMapper on entity.CategoryEntity {
  CategoriesCompanion toCompanion() => CategoriesCompanion(
        id: id == null ? const Value.absent() : Value(id!),
        name: Value(name),
        displayName: Value(displayName),
        colorValue: Value(colorValue),
        sortOrder: Value(sortOrder),
      );
}

@lazySingleton
class CategoryLocalDatasource {
  final AppDatabase _db;
  CategoryLocalDatasource(this._db);

  Stream<List<Category>> watchAll() {
    return (_db.select(_db.categories)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<List<Category>> getAll() {
    return (_db.select(_db.categories)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<Category?> getById(int id) {
    return (_db.select(_db.categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<Category?> getByName(String name) {
    return (_db.select(_db.categories)..where((t) => t.name.equals(name)))
        .getSingleOrNull();
  }

  Future<int> insert(CategoriesCompanion c) =>
      _db.into(_db.categories).insert(c);

  Future<void> update(CategoriesCompanion c) =>
      _db.update(_db.categories).replace(c);

  Future<void> delete(int id) =>
      (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();

  Future<int> count() async {
    final count = _db.categories.id.count();
    final q = _db.selectOnly(_db.categories)..addColumns([count]);
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }
}
