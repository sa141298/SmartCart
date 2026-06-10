import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';

class AddItemBottomSheet extends StatefulWidget {
  final int listId;
  const AddItemBottomSheet({super.key, required this.listId});

  @override
  State<AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends State<AddItemBottomSheet> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController(text: '0');
  final _qtyController = TextEditingController(text: '1');
  String _categoryName = 'other';

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final item = ShoppingItemEntity(
      listId: widget.listId,
      productName: name,
      category: _categoryName,
      estimatedPrice: double.tryParse(_priceController.text) ?? 0,
      quantityToBuy: int.tryParse(_qtyController.text) ?? 1,
      unit: 'unidad',
      isPurchased: false,
      isNeeded: true,
    );
    await context.read<ShoppingCubit>().addItem(item);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Agregar item', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ScTextField(controller: _nameController, label: 'Producto'),
            const SizedBox(height: 12),
            ScTextField(
              controller: _priceController,
              label: 'Precio estimado',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            ScTextField(
              controller: _qtyController,
              label: 'Cantidad',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final categories = context.select<CategoryCubit, List<CategoryEntity>>(
                (c) => c.state is CategoriesLoaded ? (c.state as CategoriesLoaded).categories : [],
              );
              return DropdownButtonFormField<String>(
                initialValue: _categoryName,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: categories
                    .map((cat) => DropdownMenuItem(value: cat.name, child: Text(cat.displayName)))
                    .toList(),
                onChanged: (v) => setState(() => _categoryName = v ?? 'other'),
              );
            }),
            const SizedBox(height: 16),
            ScButton(label: 'Agregar', onPressed: _add),
          ],
        ),
      ),
    );
  }
}
