import 'package:equatable/equatable.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';

abstract class ShoppingState extends Equatable {
  const ShoppingState();
  @override
  List<Object?> get props => [];
}

class ShoppingInitial extends ShoppingState {}

class ShoppingLoading extends ShoppingState {}

class ShoppingListsLoaded extends ShoppingState {
  final List<ShoppingListEntity> lists;
  const ShoppingListsLoaded(this.lists);
  @override
  List<Object?> get props => [lists];
}

class ShoppingDetailLoaded extends ShoppingState {
  final ShoppingListEntity list;
  const ShoppingDetailLoaded(this.list);
  @override
  List<Object?> get props => [list];
}

class ShoppingLimitReached extends ShoppingState {
  final String message;
  const ShoppingLimitReached(this.message);
  @override
  List<Object?> get props => [message];
}

class ShoppingError extends ShoppingState {
  final String message;
  const ShoppingError(this.message);
  @override
  List<Object?> get props => [message];
}
