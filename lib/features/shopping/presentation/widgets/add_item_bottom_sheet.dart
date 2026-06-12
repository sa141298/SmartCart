import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';
import 'package:smartcart/shared/widgets/unit_selector.dart';
import 'package:smartcart/shared/widgets/unit_text.dart';

class AddItemBottomSheet extends StatefulWidget {
  final int listId;
  final ShoppingCubit shoppingCubit;
  final ShoppingItemEntity? existingItem;
  const AddItemBottomSheet({super.key, required this.listId, required this.shoppingCubit, this.existingItem});

  @override
  State<AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends State<AddItemBottomSheet> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController(text: '');
  final _qtyController = TextEditingController(text: '1');
  final _unitController = TextEditingController(text: 'unidad');
  final _nameFocus = FocusNode();
  String _categoryName = 'other';
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  Product? _selectedProduct;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    if (existing != null) {
      _nameController.text = existing.productName;
      _priceController.text = existing.estimatedPrice.toStringAsFixed(2);
      _qtyController.text = existing.quantityToBuy.toString();
      _unitController.text = existing.unit;
      _categoryName = existing.category;
    }
    _loadProducts();
    _nameController.addListener(_onNameChanged);
    _priceController.addListener(_updateTotal);
    _qtyController.addListener(_updateTotal);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _priceController.removeListener(_updateTotal);
    _qtyController.removeListener(_updateTotal);
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    _unitController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await getIt<ProductRepository>().getAllProducts();
      if (mounted) setState(() => _allProducts = products);
    } catch (_) {}
  }

  void _onNameChanged() {
    final query = _nameController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredProducts = []);
      return;
    }
    if (_selectedProduct != null && _selectedProduct!.name.toLowerCase() != query) {
      _selectedProduct = null;
    }
    setState(() {
      _filteredProducts = _allProducts
          .where((p) => p.name.toLowerCase().contains(query))
          .take(8)
          .toList();
    });
  }

  void _selectProduct(Product product) {
    _selectedProduct = product;
    _nameController.text = product.name;
    _nameController.selection = TextSelection.fromPosition(
      TextPosition(offset: product.name.length),
    );
    _priceController.text = product.estimatedPrice.toStringAsFixed(2);
    _unitController.text = product.unit;
    _categoryName = product.category;
    _filteredProducts = [];
    _nameFocus.unfocus();
    setState(() {});
  }

  double get _total {
    final qty = double.tryParse(_qtyController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;
    return qty * price;
  }

  void _updateTotal() => setState(() {});

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final existing = widget.existingItem;
    final item = ShoppingItemEntity(
      id: existing?.id,
      listId: widget.listId,
      productId: existing?.productId ?? _selectedProduct?.id,
      productName: name,
      category: _categoryName,
      estimatedPrice: double.tryParse(_priceController.text) ?? 0,
      quantityToBuy: int.tryParse(_qtyController.text) ?? 1,
      unit: _unitController.text.trim().isEmpty ? 'unidad' : _unitController.text.trim(),
      isPurchased: existing?.isPurchased ?? false,
      isNeeded: existing?.isNeeded ?? true,
    );
    if (existing != null) {
      await widget.shoppingCubit.updateItem(item);
    } else {
      await widget.shoppingCubit.addItem(item);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final categories = context.select<CategoryCubit, List<CategoryEntity>>(
      (c) => c.state is CategoriesLoaded ? (c.state as CategoriesLoaded).categories : [],
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.existingItem != null ? 'Editar item' : 'Agregar item', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),

            // --- Producto con sugerencias ---
            TextFormField(
              controller: _nameController,
              focusNode: _nameFocus,
              decoration: InputDecoration(
                hintText: 'Buscar o escribir producto',
                labelText: 'Producto',
                suffixIcon: _selectedProduct != null
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _selectedProduct = null;
                          _nameController.clear();
                          _priceController.clear();
                          _unitController.text = 'unidad';
                          _categoryName = 'other';
                        },
                      )
                    : null,
              ),
            ),
            if (_filteredProducts.isNotEmpty)
              Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).colorScheme.surface,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _filteredProducts.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final p = _filteredProducts[i];
                    return ListTile(
                      dense: true,
                      leading: Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Row(
                        children: [
                          UnitText(unit: p.unit),
                          Text(' · ${CurrencyFormatter.format(p.estimatedPrice)}'),
                        ],
                      ),
                      onTap: () => _selectProduct(p),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- Precio, Cantidad, Total lado a lado ---
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 3,
                  child: ScTextField(
                    controller: _priceController,
                    label: 'Precio',
                    keyboardType: TextInputType.number,
                    prefix: const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Text('RD\$', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ScTextField(
                    controller: _qtyController,
                    label: 'Cant.',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total', style: TextStyle(fontSize: 11, color: AppColors.primary.withValues(alpha: 0.7))),
                      Text(
                        CurrencyFormatter.format(_total),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // --- Unidad ---
            UnitSelector(controller: _unitController),
            const SizedBox(height: 12),

            // --- Categoría ---
            DropdownButtonFormField<String>(
              initialValue: _categoryName,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: categories
                  .map((cat) => DropdownMenuItem(value: cat.name, child: Text(cat.displayName)))
                  .toList(),
              onChanged: (v) => setState(() => _categoryName = v ?? 'other'),
            ),
            const SizedBox(height: 16),

            ScButton(label: widget.existingItem != null ? 'Guardar cambios' : 'Agregar', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
