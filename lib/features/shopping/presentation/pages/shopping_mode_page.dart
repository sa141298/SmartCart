import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_item.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_state.dart';
import 'package:smartcart/shared/models/category.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/unit_text.dart';

class ShoppingModePage extends StatefulWidget {
  final int listId;
  final int? budgetId;
  final String? budgetName;
  final double? budgetTotalAmount;

  const ShoppingModePage({
    super.key,
    required this.listId,
    this.budgetId,
    this.budgetName,
    this.budgetTotalAmount,
  });

  @override
  State<ShoppingModePage> createState() => _ShoppingModePageState();
}

class _ShoppingModePageState extends State<ShoppingModePage> {
  final Set<int> _collectedIds = {};
  final Map<int, int> _quantities = {};
  final Map<int, TextEditingController> _priceControllers = {};
  final Map<int, double> _originalPrices = {};
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _collapsed = {};
  String _searchQuery = '';
  String _sortBy = 'category';
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ShoppingCubit>();
    final st = cubit.state;
    if (st is! ShoppingDetailLoaded || st.list.id != widget.listId) {
      cubit.loadDetail(widget.listId);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    for (final c in _priceControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggleCollapse(String categoryName) {
    setState(() {
      if (_collapsed.contains(categoryName)) {
        _collapsed.remove(categoryName);
      } else {
        _collapsed.add(categoryName);
      }
    });
  }

  void _ensureInit(ShoppingItemEntity item) {
    final id = item.id!;
    _quantities.putIfAbsent(id, () => item.quantityToBuy);
    _priceControllers.putIfAbsent(id, () => TextEditingController(
      text: item.estimatedPrice.toStringAsFixed(2),
    ));
    _originalPrices.putIfAbsent(id, () => item.estimatedPrice);
  }

  Future<void> _onPriceChanged(ShoppingItemEntity item) async {
    final id = item.id!;
    final newPrice = double.tryParse(_priceControllers[id]?.text ?? '');
    if (newPrice == null || newPrice == _originalPrices[id]) return;

    final cubit = context.read<ShoppingCubit>();
    await cubit.updateItem(item.copyWith(estimatedPrice: newPrice));

    if (!mounted) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Actualizar precio en catálogo?'),
        content: Text(
          '${item.productName}\n'
          'Precio actual: ${CurrencyFormatter.format(_originalPrices[id]!)}\n'
          'Nuevo: ${CurrencyFormatter.format(newPrice)}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sí')),
        ],
      ),
    );
    if (accepted == true && item.productId != null) {
      final productRepo = GetIt.I<ProductRepository>();
      final existing = await productRepo.getProductById(item.productId!);
      if (existing != null) {
        await productRepo.saveProduct(existing.copyWith(
          estimatedPrice: newPrice,
          updatedAt: DateTime.now(),
        ));
      }
    }
  }

  void _toggleCollected(int itemId) {
    setState(() {
      if (_collectedIds.contains(itemId)) {
        _collectedIds.remove(itemId);
      } else {
        _collectedIds.add(itemId);
      }
    });
    final cubit = context.read<ShoppingCubit>();
    final st = cubit.state;
    if (st is ShoppingDetailLoaded) {
      final i = st.list.items.firstWhere((e) => e.id! == itemId);
      cubit.updateItem(i.copyWith(isPurchased: _collectedIds.contains(itemId)));
    }
  }

  void _toggleCategory(List<ShoppingItemEntity> items) {
    final allCollected = items.every((i) => _collectedIds.contains(i.id!));
    setState(() {
      for (final item in items) {
        if (allCollected) {
          _collectedIds.remove(item.id!);
        } else {
          _collectedIds.add(item.id!);
        }
      }
    });
    final cubit = context.read<ShoppingCubit>();
    for (final item in items) {
      cubit.updateItem(item.copyWith(isPurchased: _collectedIds.contains(item.id!)));
    }
  }

  void _decrement(int itemId) {
    setState(() {
      final current = _quantities[itemId] ?? 1;
      if (current > 1) _quantities[itemId] = current - 1;
    });
    _persistQuantity(itemId);
  }

  void _increment(int itemId) {
    setState(() {
      _quantities[itemId] = (_quantities[itemId] ?? 1) + 1;
    });
    _persistQuantity(itemId);
  }

  void _persistQuantity(int itemId) {
    final cubit = context.read<ShoppingCubit>();
    final st = cubit.state;
    if (st is ShoppingDetailLoaded) {
      final i = st.list.items.firstWhere((e) => e.id! == itemId);
      cubit.updateItem(i.copyWith(quantityToBuy: _quantities[itemId] ?? 1));
    }
  }

  double _itemTotal(int itemId) {
    final qty = _quantities[itemId] ?? 1;
    final price = double.tryParse(_priceControllers[itemId]?.text ?? '') ?? 0;
    return qty * price;
  }

  double get _totalCollected {
    final cubit = context.read<ShoppingCubit>();
    final st = cubit.state;
    if (st is! ShoppingDetailLoaded) return 0;
    double total = 0;
    for (final item in st.list.items) {
      final isCollected = _collectedIds.contains(item.id!) ||
          (!_initialized && item.isPurchased);
      if (isCollected) {
        final qty = _quantities[item.id!] ?? item.quantityToBuy;
        final price = double.tryParse(_priceControllers[item.id!]?.text ?? '') ?? item.estimatedPrice;
        total += qty * price;
      }
    }
    return total;
  }

  Future<void> _complete() async {
    final cubit = context.read<ShoppingCubit>();
    final state = cubit.state;
    if (state is! ShoppingDetailLoaded) return;

    final historyItems = <PurchaseHistoryItemEntity>[];
    for (final itemId in _collectedIds) {
      final qty = _quantities[itemId] ?? 1;
      final price = double.tryParse(_priceControllers[itemId]?.text ?? '') ?? 0;
      await cubit.markPurchased(itemId, realPrice: price, quantityBought: qty);

      final item = state.list.items.firstWhere((i) => i.id! == itemId);
      historyItems.add(PurchaseHistoryItemEntity(
        productName: item.productName,
        category: item.category,
        quantityBought: qty,
        realPrice: price,
        lineTotal: qty * price,
      ));
    }

    final totalAmount = historyItems.fold(0.0, (s, e) => s + e.lineTotal);
    await cubit.savePurchaseHistory(
      widget.listId,
      state.list.name,
      totalAmount,
      historyItems,
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: BlocBuilder<ShoppingCubit, ShoppingState>(
        builder: (context, state) {
          if (state is! ShoppingDetailLoaded) {
            return AppBar(toolbarHeight: 90);
          }
          final list = state.list;
          final totalItems = list.items.length;
          final collectedCount = _initialized
              ? _collectedIds.length
              : list.items.where((i) => i.isPurchased).length;
          final progress = totalItems > 0 ? collectedCount / totalItems : 0.0;

          return AppBar(
            toolbarHeight: 90,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(list.name, style: const TextStyle(fontSize: 18))),
                    Text(
                      CurrencyFormatter.format(list.estimatedTotal),
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(value: progress, minHeight: 24, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, color: AppColors.primary),
                          ),
                          Text(
                            '$collectedCount/$totalItems',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${(progress * 100).toInt()}%',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Comprado: ${CurrencyFormatter.format(_totalCollected)}',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
          );
        },
      ),
      ),
      body: BlocConsumer<ShoppingCubit, ShoppingState>(
        listener: (context, state) {
          if (state is ShoppingError && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ShoppingDetailLoaded) {
            return _buildBody(state.list);
          }
          if (state is ShoppingError) {
            return Center(child: Text(state.message));
          }
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando lista...'),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<ShoppingCubit, ShoppingState>(
        builder: (context, state) {
          return _ModeBottomBar(totalCollected: _totalCollected, onComplete: _complete);
        },
      ),
    );
  }

  Widget _buildBody(ShoppingListEntity list) {
    if (list.items.isEmpty) return const Center(child: Text('No hay items en esta lista'));

    if (!_initialized) {
      for (final item in list.items) {
        if (item.isPurchased) _collectedIds.add(item.id!);
      }
      _initialized = true;
    }

    for (final item in list.items) {
      _ensureInit(item);
    }

    final catState = context.read<CategoryCubit>().state;
    final categories = catState is CategoriesLoaded ? catState.categories : <CategoryEntity>[];
    final catMap = {for (final c in categories) c.name: c};

    final grouped = <String, List<ShoppingItemEntity>>{};
    for (final item in list.items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    var sections = grouped.entries.map((e) {
      var items = e.value.toList();
      if (_sortBy == 'alphabetical') {
        items.sort((a, b) => a.productName.compareTo(b.productName));
      } else if (_sortBy == 'price') {
        items.sort((a, b) => a.estimatedPrice.compareTo(b.estimatedPrice));
      }
      final cat = catMap[e.key];
      return _ModeCategory(
        categoryName: e.key,
        displayName: cat?.displayName ?? ProductCategory.fromString(e.key).displayName,
        color: cat != null ? Color(cat.colorValue) : AppColors.primary,
        icon: ProductCategory.fromString(e.key).icon,
        items: items,
      );
    }).toList();
    if (_sortBy == 'category' || _sortBy == 'alphabetical') {
      sections.sort((a, b) => _sortBy == 'category'
          ? b.items.length.compareTo(a.items.length)
          : a.displayName.compareTo(b.displayName));
    }

    final query = _searchQuery.trim().toLowerCase();
    final flatList = <dynamic>[];
    for (final section in sections) {
      final filtered = query.isEmpty
          ? section.items
          : section.items.where((i) => i.productName.toLowerCase().contains(query)).toList();
      if (query.isNotEmpty && filtered.isEmpty) continue;
      flatList.add(section);
      if (query.isNotEmpty || !_collapsed.contains(section.categoryName)) {
        flatList.addAll(filtered);
      }
    }

    final showFilters = list.items.length > 10;

    return Column(
      children: [
        if (showFilters) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar artículo...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                const SizedBox(width: 6),
                _SortBtn(
                  icon: Icons.sort_by_alpha,
                  active: _sortBy == 'alphabetical',
                  onTap: () => setState(() => _sortBy = _sortBy == 'alphabetical' ? 'category' : 'alphabetical'),
                ),
                const SizedBox(width: 4),
                _SortBtn(
                  icon: Icons.attach_money,
                  active: _sortBy == 'price',
                  onTap: () => setState(() => _sortBy = _sortBy == 'price' ? 'category' : 'price'),
                ),
                const SizedBox(width: 4),
                _SortBtn(
                  icon: Icons.category,
                  active: _sortBy == 'category',
                  onTap: () => setState(() => _sortBy = 'category'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
        if (flatList.isEmpty)
          const Expanded(child: Center(child: Text('No se encontraron artículos')))
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: flatList.length,
              itemBuilder: (context, i) {
                if (flatList[i] is _ModeCategory) {
                  final s = flatList[i] as _ModeCategory;
                  final catCollected = s.items.where((it) => _collectedIds.contains(it.id!)).length;
                  final catCollectedAmount = s.items.fold(0.0, (sum, it) =>
                      _collectedIds.contains(it.id!) ? sum + _itemTotal(it.id!) : sum);
                  final catEstimate = s.items.fold(0.0, (sum, it) =>
                      sum + it.estimatedPrice * it.quantityToBuy);
                  return _ModeCategoryHeader(
                    section: s,
                    collectedCount: catCollected,
                    collectedAmount: catCollectedAmount,
                    totalEstimate: catEstimate,
                    isCollapsed: _collapsed.contains(s.categoryName),
                    onToggleCollapse: () => _toggleCollapse(s.categoryName),
                    onToggleAll: () => _toggleCategory(s.items),
                  );
                }
                final item = flatList[i] as ShoppingItemEntity;
                return _ModeItemTile(
                  item: item,
                  isCollected: _collectedIds.contains(item.id!),
                  quantity: _quantities[item.id!] ?? item.quantityToBuy,
                  priceController: _priceControllers[item.id!]!,
                  onToggleCollected: () => _toggleCollected(item.id!),
                  onDecrement: () => _decrement(item.id!),
                  onIncrement: () => _increment(item.id!),
                  onPriceChanged: (price) => _onPriceChanged(item),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SortBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _SortBtn({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? AppColors.primary : Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Icon(icon, size: 18, color: active ? Theme.of(context).colorScheme.onPrimary : null),
      ),
    );
  }
}

class _ModeCategory {
  final String categoryName;
  final String displayName;
  final Color color;
  final IconData icon;
  final List<ShoppingItemEntity> items;
  _ModeCategory({
    required this.categoryName,
    required this.displayName,
    required this.color,
    required this.icon,
    required this.items,
  });
}

class _ModeCategoryHeader extends StatelessWidget {
  final _ModeCategory section;
  final int collectedCount;
  final double collectedAmount;
  final double totalEstimate;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;
  final VoidCallback onToggleAll;

  const _ModeCategoryHeader({
    required this.section,
    required this.collectedCount,
    required this.collectedAmount,
    required this.totalEstimate,
    required this.isCollapsed,
    required this.onToggleCollapse,
    required this.onToggleAll,
  });

  @override
  Widget build(BuildContext context) {
    final totalCount = section.items.length;
    final progress = totalCount > 0 ? collectedCount / totalCount : 0.0;

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 2),
      child: InkWell(
        onTap: onToggleCollapse,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onToggleAll,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(section.icon, size: 18, color: section.color),
                        const SizedBox(width: 4),
                        Container(
                          width: 3, height: 18,
                          decoration: BoxDecoration(color: section.color, borderRadius: BorderRadius.circular(2)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${section.displayName} $collectedCount/$totalCount',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ),
                Text(
                  '${CurrencyFormatter.format(collectedAmount)} / ${CurrencyFormatter.format(totalEstimate)}',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: 8),
                Icon(
                  isCollapsed ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                  size: 22,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            if (!isCollapsed) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: progress, minHeight: 6, color: section.color),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeItemTile extends StatefulWidget {
  final ShoppingItemEntity item;
  final bool isCollected;
  final int quantity;
  final TextEditingController priceController;
  final VoidCallback onToggleCollected;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final ValueChanged<double>? onPriceChanged;

  const _ModeItemTile({
    required this.item,
    required this.isCollected,
    required this.quantity,
    required this.priceController,
    required this.onToggleCollected,
    required this.onDecrement,
    required this.onIncrement,
    this.onPriceChanged,
  });

  @override
  State<_ModeItemTile> createState() => _ModeItemTileState();
}

class _ModeItemTileState extends State<_ModeItemTile> {
  late final FocusNode _focusNode;
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
    widget.priceController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    widget.priceController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final current = double.tryParse(widget.priceController.text) ?? 0;
    _edited = current != widget.item.estimatedPrice;
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && _edited) {
      final newPrice = double.tryParse(widget.priceController.text) ?? 0;
      if (newPrice != widget.item.estimatedPrice) {
        widget.onPriceChanged?.call(newPrice);
      }
      _edited = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final price = double.tryParse(widget.priceController.text) ?? 0;
    final total = price * widget.quantity;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Transform.scale(
                scale: 1.3,
                child: Checkbox(
                  value: widget.isCollected,
                  activeColor: AppColors.primary,
                  onChanged: (_) => widget.onToggleCollected(),
                ),
              ),
              _ModeItemImage(item: widget.item),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.item.productName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: widget.isCollected
                                  ? Theme.of(context).colorScheme.onSurfaceVariant
                                  : null,
                            ),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(total),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: widget.isCollected ? AppColors.primary : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            UnitText(unit: widget.item.unit),
                            Text(
                              ' ×',
                              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TextField(
                            focusNode: _focusNode,
                            controller: widget.priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                              prefix: const Padding(
                                padding: EdgeInsets.only(right: 2),
                                child: Text('RD\$', style: TextStyle(fontSize: 11)),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _QtyChip(value: widget.quantity, onDecrement: widget.onDecrement, onIncrement: widget.onIncrement),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QtyChip extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QtyChip({required this.value, required this.onDecrement, required this.onIncrement});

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
            onTap: onDecrement,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Icon(Icons.remove, size: 16),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
            ),
            child: Text('$value', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Icon(Icons.add, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeItemImage extends StatelessWidget {
  final ShoppingItemEntity item;
  const _ModeItemImage({required this.item});

  @override
  Widget build(BuildContext context) {
    final cat = ProductCategory.fromString(item.category);
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: cat.color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(cat.icon, color: cat.color, size: 28),
    );
  }
}

class _ModeBottomBar extends StatelessWidget {
  final double totalCollected;
  final VoidCallback onComplete;

  const _ModeBottomBar({required this.totalCollected, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Total: ${CurrencyFormatter.format(totalCollected)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              fit: FlexFit.loose,
              child: ScButton(
                label: 'Completar compra',
                onPressed: totalCollected > 0 ? onComplete : null,
              ),
            ),
          ],
        ),
    );
  }
}
