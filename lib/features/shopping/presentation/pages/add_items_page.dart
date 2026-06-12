import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/features/products/presentation/cubit/products_cubit.dart';
import 'package:smartcart/features/products/presentation/pages/product_form_page.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_state.dart';
import 'package:smartcart/shared/models/category.dart';
import 'package:smartcart/shared/widgets/unit_text.dart';

class AddItemsPage extends StatefulWidget {
  final int listId;
  final ShoppingCubit shoppingCubit;

  const AddItemsPage({
    super.key,
    required this.listId,
    required this.shoppingCubit,
  });

  @override
  State<AddItemsPage> createState() => _AddItemsPageState();
}

class _AddItemsPageState extends State<AddItemsPage> {
  final Map<int, int> _quantities = {};
  final Map<int, TextEditingController> _priceControllers = {};
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<Product> _defaultProducts = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = '';
  StreamSubscription<List<Product>>? _productSub;
  StreamSubscription<List<Product>>? _defaultSub;
  bool _initialized = false;
  bool _showOnlySelected = false;

  @override
  void initState() {
    super.initState();
    widget.shoppingCubit.loadDetail(widget.listId);
    getIt<ProductRepository>().seedDefaults();
    _productSub = getIt<ProductRepository>().watchAllProducts().listen(
      (products) {
        setState(() => _allProducts = products);
        _applyFilters();
      },
    );
    _defaultSub = getIt<ProductRepository>().watchDefaultProducts().listen(
      (products) {
        setState(() {
          _defaultProducts = products;
          for (final p in products) {
            if (p.id != null && !_priceControllers.containsKey(p.id)) {
              _priceControllers[p.id!] = TextEditingController(text: '0');
            }
          }
        });
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _productSub?.cancel();
    _defaultSub?.cancel();
    for (final c in _priceControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _initQuantities(ShoppingDetailLoaded state) {
    if (_initialized) return;
    setState(() {
      for (final item in state.list.items) {
        if (item.productId != null) {
          _quantities[item.productId!] = item.quantityToBuy;
        }
      }
      _initialized = true;
    });
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredProducts = _allProducts.where((p) {
        if (_selectedCategory.isNotEmpty && p.category != _selectedCategory) return false;
        if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) return false;
        if (_showOnlySelected && (_quantities[p.id] ?? 0) <= 0) return false;
        return true;
      }).toList();
    });
  }

  void _setQuantity(int productId, int quantity) {
    setState(() => _quantities[productId] = quantity);
    widget.shoppingCubit.upsertListItem(
      listId: widget.listId,
      productId: productId,
      productName: _allProducts.firstWhere((p) => p.id == productId).name,
      category: _allProducts.firstWhere((p) => p.id == productId).category,
      estimatedPrice: _allProducts.firstWhere((p) => p.id == productId).estimatedPrice,
      unit: _allProducts.firstWhere((p) => p.id == productId).unit,
      quantity: quantity,
    );
  }

  void _setDefaultQuantity(Product product, int quantity) {
    double price = double.tryParse(_priceControllers[product.id]?.text.trim() ?? '0') ?? 0;
    if (price < 0) price = 0;
    setState(() => _quantities[product.id!] = quantity);
    if (quantity > 0 && price > 0) {
      getIt<ProductRepository>().saveProduct(product.copyWith(estimatedPrice: price));
    }
    widget.shoppingCubit.upsertListItem(
      listId: widget.listId,
      productId: product.id,
      productName: product.name,
      category: product.category,
      estimatedPrice: price,
      unit: product.unit,
      quantity: quantity,
    );
  }

  Future<void> _createProduct({String? initialName}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<ProductsCubit>(),
          child: ProductFormPage(initialName: initialName),
        ),
      ),
    );
  }

  double get _total {
    double t = 0;
    for (final p in _allProducts) {
      final qty = _quantities[p.id] ?? 0;
      if (qty > 0) t += qty * p.estimatedPrice;
    }
    for (final p in _defaultProducts) {
      final qty = _quantities[p.id] ?? 0;
      if (qty > 0) {
        final price = double.tryParse(_priceControllers[p.id]?.text.trim() ?? '0') ?? 0;
        t += qty * price;
      }
    }
    return t;
  }

  int get _selectedCount => _quantities.values.where((q) => q > 0).length;

  @override
  Widget build(BuildContext context) {
    final categories = context.select<CategoryCubit, List<CategoryEntity>>(
      (c) => c.state is CategoriesLoaded ? (c.state as CategoriesLoaded).categories : [],
    );

    return BlocListener<ShoppingCubit, ShoppingState>(
      bloc: widget.shoppingCubit,
      listener: (context, state) {
        if (state is ShoppingDetailLoaded) {
          _initQuantities(state);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Agregar artículos'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Crear producto',
              onPressed: () => _createProduct(),
            ),
            IconButton(
              icon: const Icon(Icons.check),
              tooltip: 'Listo',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildTotalBar(),
            _buildSearchBar(),
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    TabBar(
                      tabs: const [
                        Tab(text: 'Sugerencias'),
                        Tab(text: 'Catálogo'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildSuggestionsTab(),
                          _buildCatalogTab(categories),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shopping_cart, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            _selectedCount > 0
                ? '$_selectedCount artículos · ${CurrencyFormatter.format(_total)}'
                : 'Ningún artículo seleccionado',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Buscar producto...',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    _applyFilters();
                  },
                )
              : null,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onChanged: (_) => _applyFilters(),
      ),
    );
  }

  Widget _buildCategoryChips(List<CategoryEntity> categories) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChip('Todas', ''),
                  ...categories.map((c) => _buildChip(c.displayName, c.name)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => setState(() {
              _showOnlySelected = !_showOnlySelected;
              _applyFilters();
            }),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: _showOnlySelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _showOnlySelected ? AppColors.primary : Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 16,
                    color: _showOnlySelected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  if (_showOnlySelected) ...[
                    const SizedBox(width: 4),
                    Text('$_selectedCount', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, String value) {
    final selected = _selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => setState(() {
          _selectedCategory = selected ? '' : value;
          _applyFilters();
        }),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? Theme.of(context).colorScheme.onPrimary : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsTab() {
    final query = _searchController.text.trim().toLowerCase();
    final suggestions = _defaultProducts.where((p) {
      if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) return false;
      return true;
    }).toList();

    if (suggestions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lightbulb_outline, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              query.isNotEmpty ? 'Sin sugerencias para "$query"' : 'No hay sugerencias disponibles',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline, size: 16, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                '${suggestions.length} sugerencias',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
              ),
              const Spacer(),
              Text('asigna precio y cantidad', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        ...suggestions.map((p) => _SuggestionCard(
          product: p,
          quantity: _quantities[p.id!] ?? 0,
          priceController: _priceControllers[p.id!]!,
          onQuantityChanged: (q) => _setDefaultQuantity(p, q),
        )),
      ],
    );
  }

  Widget _buildCatalogTab(List<CategoryEntity> categories) {
    final query = _searchController.text.trim();

    if (_allProducts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final noResults = _filteredProducts.isEmpty && query.isNotEmpty;

    return Column(
      children: [
        _buildCategoryChips(categories),
        Expanded(
          child: noResults
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text('No se encontraron productos', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      if (query.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add, size: 18),
                          label: Text('Crear "$query"'),
                          onPressed: () => _createProduct(initialName: query),
                        ),
                      ],
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _filteredProducts.length,
                  itemBuilder: (context, i) {
                    final p = _filteredProducts[i];
                    final qty = _quantities[p.id!] ?? 0;
                    return _ProductCard(
                      product: p,
                      quantity: qty,
                      onQuantityChanged: (q) => _setQuantity(p.id!, q),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cat = ProductCategory.fromString(product.category);
    final total = quantity * product.estimatedPrice;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(cat.icon, color: cat.color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(product.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          '${CurrencyFormatter.format(product.estimatedPrice)} · ',
                          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                        UnitText(unit: product.unit),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (quantity > 0)
                Text(
                  CurrencyFormatter.format(total),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              const SizedBox(width: 8),
              _CompactQtyChip(value: quantity, onChanged: onQuantityChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatefulWidget {
  final Product product;
  final int quantity;
  final TextEditingController priceController;
  final ValueChanged<int> onQuantityChanged;

  const _SuggestionCard({
    required this.product,
    required this.quantity,
    required this.priceController,
    required this.onQuantityChanged,
  });

  @override
  State<_SuggestionCard> createState() => _SuggestionCardState();
}

class _SuggestionCardState extends State<_SuggestionCard> {
  @override
  Widget build(BuildContext context) {
    final cat = ProductCategory.fromString(widget.product.category);
    final price = double.tryParse(widget.priceController.text.trim()) ?? 0;
    final total = widget.quantity * price;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(cat.icon, color: cat.color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.product.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        SizedBox(
                          width: 90,
                          height: 32,
                          child: TextField(
                            controller: widget.priceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                            ],
                            decoration: InputDecoration(
                              prefixText: 'RD\$ ',
                              prefixStyle: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(child: UnitText(unit: widget.product.unit)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.quantity > 0)
                Text(
                  CurrencyFormatter.format(total),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              const SizedBox(width: 8),
              _CompactQtyChip(value: widget.quantity, onChanged: widget.onQuantityChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactQtyChip extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _CompactQtyChip({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: value > 0 ? () => onChanged(value - 1) : null,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Icon(
                value > 0 ? Icons.remove : Icons.add,
                size: 16,
                color: value > 0 ? null : AppColors.primary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
            ),
            child: Text(
              '$value',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          InkWell(
            onTap: () => onChanged(value + 1),
            borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Icon(Icons.add, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}
