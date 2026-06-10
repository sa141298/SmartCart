import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/domain/usecases/category_usecases.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';

@injectable
class CategoryCubit extends Cubit<CategoryState> {
  final GetCategories _getCategories;
  final CreateCategory _createCategory;
  final UpdateCategory _updateCategory;
  final DeleteCategory _deleteCategory;

  StreamSubscription<List<CategoryEntity>>? _sub;

  CategoryCubit(
    this._getCategories,
    this._createCategory,
    this._updateCategory,
    this._deleteCategory,
  ) : super(CategoryLoading());

  void load() {
    _sub?.cancel();
    _sub = _getCategories().listen(
      (categories) {
        if (!isClosed) emit(CategoriesLoaded(categories));
      },
      onError: (Object e) {
        if (!isClosed) emit(CategoryError(e.toString()));
      },
    );
  }

  Future<bool> create(CategoryEntity category) async {
    try {
      await _createCategory(category);
      return true;
    } catch (e) {
      if (!isClosed) emit(CategoryError(e.toString()));
      return false;
    }
  }

  Future<bool> update(CategoryEntity category) async {
    try {
      await _updateCategory(category);
      return true;
    } catch (e) {
      if (!isClosed) emit(CategoryError(e.toString()));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await _deleteCategory(id);
      return true;
    } catch (e) {
      if (!isClosed) emit(CategoryError(e.toString()));
      return false;
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
