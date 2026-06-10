import 'package:smartcart/features/categories/domain/entities/category.dart';

abstract class CategoryRepository {
  Future<List<CategoryEntity>> getAll();
  Stream<List<CategoryEntity>> watchAll();
  Future<CategoryEntity?> getById(int id);
  Future<CategoryEntity?> getByName(String name);
  Future<int> create(CategoryEntity category);
  Future<void> update(CategoryEntity category);
  Future<void> delete(int id);
  Future<void> seedDefaults();
}
