import 'package:injectable/injectable.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/domain/repositories/category_repository.dart';

@lazySingleton
class GetCategories {
  final CategoryRepository _repo;
  GetCategories(this._repo);
  Stream<List<CategoryEntity>> call() => _repo.watchAll();
}

@lazySingleton
class CreateCategory {
  final CategoryRepository _repo;
  CreateCategory(this._repo);
  Future<int> call(CategoryEntity category) => _repo.create(category);
}

@lazySingleton
class UpdateCategory {
  final CategoryRepository _repo;
  UpdateCategory(this._repo);
  Future<void> call(CategoryEntity category) => _repo.update(category);
}

@lazySingleton
class DeleteCategory {
  final CategoryRepository _repo;
  DeleteCategory(this._repo);
  Future<void> call(int id) => _repo.delete(id);
}
