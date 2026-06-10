# SmartCart — Prompt Maestro para Construcción Completa con IA
> Versión 1.0 · Flutter · Clean Architecture · Material Design 3
> Copia este prompt completo y entrégaselo a la IA que construirá la app.

---

## 🎯 INSTRUCCIONES PARA LA IA CONSTRUCTORA

Eres un desarrollador Flutter senior especializado en Clean Architecture, Material Design 3 y SQLite local. Tu tarea es construir **SmartCart**, una app de gestión de compras de supermercado con control de presupuesto. Debes seguir este documento como fuente única de verdad. **No improvises patrones distintos a los aquí definidos.** Si algo no está especificado, pregunta antes de decidir.

### Reglas de construcción
1. Genera un módulo completo a la vez: modelos → repositorio → usecase → cubit → UI.
2. Nunca mezcles lógica de negocio en widgets. Toda lógica va en Cubits o UseCases.
3. Siempre escribe el código completo del archivo, sin `// ... resto del código`.
4. Incluye todos los imports necesarios en cada archivo.
5. Cada widget complejo debe tener su propio archivo.
6. Comenta las secciones de código con `// --- SECCIÓN ---` para facilitar lectura.
7. Sigue el orden de construcción definido en la sección ROADMAP.

---

## 📐 ARQUITECTURA: CLEAN ARCHITECTURE + BLOC

```
Presentación  →  Dominio  →  Datos  →  Almacenamiento
   (UI)          (Lógica)   (Repos)      (SQLite)
```

### Estructura de carpetas EXACTA

```
lib/
├── main.dart
├── app.dart                          ← MaterialApp + GoRouter + GetIt init
├── core/
│   ├── di/
│   │   └── injection.dart            ← GetIt + injectable setup
│   ├── router/
│   │   └── app_router.dart           ← GoRouter con todas las rutas
│   ├── theme/
│   │   ├── app_theme.dart            ← ThemeData light y dark
│   │   ├── app_colors.dart           ← Constantes de color
│   │   └── app_text_styles.dart      ← TextStyles reutilizables
│   ├── constants/
│   │   └── app_constants.dart        ← Strings, números, keys
│   ├── database/
│   │   ├── database.dart             ← Drift DB principal
│   │   └── database.g.dart           ← Generado por drift
│   ├── error/
│   │   ├── failures.dart             ← Clases Failure
│   │   └── exceptions.dart           ← Excepciones custom
│   └── utils/
│       ├── currency_formatter.dart
│       └── date_formatter.dart
│
├── features/
│   ├── dashboard/
│   │   ├── presentation/
│   │   │   ├── pages/dashboard_page.dart
│   │   │   ├── widgets/
│   │   │   │   ├── budget_summary_card.dart
│   │   │   │   ├── recent_list_card.dart
│   │   │   │   └── restock_alert_card.dart
│   │   │   └── cubit/
│   │   │       ├── dashboard_cubit.dart
│   │   │       └── dashboard_state.dart
│   │
│   ├── products/
│   │   ├── data/
│   │   │   ├── datasources/product_local_datasource.dart
│   │   │   └── repositories/product_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/product.dart
│   │   │   ├── repositories/product_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_all_products.dart
│   │   │       ├── save_product.dart
│   │   │       ├── delete_product.dart
│   │   │       └── update_stock.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── products_page.dart
│   │       │   └── product_form_page.dart
│   │       ├── widgets/
│   │       │   ├── product_card.dart
│   │       │   └── category_chip.dart
│   │       └── cubit/
│   │           ├── products_cubit.dart
│   │           └── products_state.dart
│   │
│   ├── shopping/
│   │   ├── data/
│   │   │   ├── datasources/shopping_local_datasource.dart
│   │   │   └── repositories/shopping_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── shopping_list.dart
│   │   │   │   └── shopping_item.dart
│   │   │   ├── repositories/shopping_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_active_lists.dart
│   │   │       ├── create_shopping_list.dart
│   │   │       ├── add_item_to_list.dart
│   │   │       ├── mark_item_purchased.dart
│   │   │       ├── duplicate_list.dart
│   │   │       └── complete_shopping_list.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── shopping_lists_page.dart
│   │       │   ├── shopping_detail_page.dart
│   │       │   └── shopping_list_form_page.dart
│   │       ├── widgets/
│   │       │   ├── shopping_list_card.dart
│   │       │   ├── shopping_item_tile.dart
│   │       │   └── add_item_bottom_sheet.dart
│   │       └── cubit/
│   │           ├── shopping_cubit.dart
│   │           └── shopping_state.dart
│   │
│   ├── budget/
│   │   ├── data/
│   │   │   ├── datasources/budget_local_datasource.dart
│   │   │   └── repositories/budget_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── budget.dart
│   │   │   │   └── budget_entry.dart
│   │   │   ├── repositories/budget_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_budgets.dart
│   │   │       ├── create_budget.dart
│   │   │       ├── get_budget_summary.dart
│   │   │       └── add_expense.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── budgets_page.dart
│   │       │   ├── budget_detail_page.dart
│   │       │   └── budget_form_page.dart
│   │       ├── widgets/
│   │       │   ├── budget_card.dart
│   │       │   ├── budget_progress_ring.dart
│   │       │   └── category_breakdown_chart.dart
│   │       └── cubit/
│   │           ├── budget_cubit.dart
│   │           └── budget_state.dart
│   │
│   ├── inventory/
│   │   ├── data/
│   │   │   ├── datasources/inventory_local_datasource.dart
│   │   │   └── repositories/inventory_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/inventory_item.dart
│   │   │   ├── repositories/inventory_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_inventory.dart
│   │   │       ├── update_stock.dart
│   │   │       └── get_restock_suggestions.dart
│   │   └── presentation/
│   │       ├── pages/inventory_page.dart
│   │       ├── widgets/
│   │       │   ├── inventory_item_card.dart
│   │       │   └── stock_adjuster_widget.dart
│   │       └── cubit/
│   │           ├── inventory_cubit.dart
│   │           └── inventory_state.dart
│   │
│   └── reports/
│       ├── data/
│       │   ├── datasources/reports_local_datasource.dart
│       │   └── repositories/reports_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── monthly_report.dart
│       │   │   └── price_history.dart
│       │   ├── repositories/reports_repository.dart
│       │   └── usecases/
│       │       ├── get_monthly_spending.dart
│       │       ├── get_category_breakdown.dart
│       │       └── get_price_history.dart
│       └── presentation/
│           ├── pages/reports_page.dart
│           ├── widgets/
│           │   ├── monthly_bar_chart.dart
│           │   ├── category_donut_chart.dart
│           │   └── price_trend_chart.dart
│           └── cubit/
│               ├── reports_cubit.dart
│               └── reports_state.dart
│
└── shared/
    ├── widgets/
    │   ├── sc_app_bar.dart            ← AppBar personalizado
    │   ├── sc_button.dart             ← Botones primario/secundario
    │   ├── sc_text_field.dart         ← TextField con validación
    │   ├── sc_chip.dart               ← Chips de categoría/estado
    │   ├── sc_bottom_sheet.dart       ← Bottom sheet base
    │   ├── sc_confirmation_dialog.dart
    │   ├── sc_empty_state.dart        ← Pantalla vacía con ilustración
    │   ├── sc_error_widget.dart
    │   ├── sc_loading_widget.dart
    │   └── sc_photo_picker.dart       ← Selector de imagen (cámara/galería)
    ├── models/
    │   └── category.dart              ← Enum de categorías
    └── extensions/
        ├── context_extensions.dart    ← Theme, MediaQuery shortcuts
        └── string_extensions.dart
```

---

## 🗄️ ESQUEMA DE BASE DE DATOS (DRIFT)

```dart
// core/database/database.dart

// --- TABLA: products ---
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get category => text()();           // enum string
  TextColumn get brand => text().nullable()();
  RealColumn get estimatedPrice => real().withDefault(const Constant(0.0))();
  TextColumn get unit => text().withDefault(const Constant('unidad'))();
  TextColumn get notes => text().nullable()();
  TextColumn get imagePath => text().nullable()(); // path local
  IntColumn get minStock => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// --- TABLA: inventory ---
class Inventory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get currentStock => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastUpdated => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastPurchased => dateTime().nullable()();
}

// --- TABLA: budgets ---
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  RealColumn get totalAmount => real()();
  TextColumn get period => text()();             // 'biweekly' | 'monthly' | 'custom'
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('active'))(); // active | completed | archived
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// --- TABLA: shopping_lists ---
class ShoppingLists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get type => text()();               // 'biweekly' | 'monthly' | 'occasional'
  IntColumn get budgetId => integer().nullable().references(Budgets, #id)();
  TextColumn get status => text().withDefault(const Constant('active'))(); // active | completed | archived
  RealColumn get estimatedTotal => real().withDefault(const Constant(0.0))();
  RealColumn get realTotal => real().withDefault(const Constant(0.0))();
  DateTimeColumn get targetDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

// --- TABLA: shopping_items ---
class ShoppingItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer().references(ShoppingLists, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  TextColumn get productName => text()();        // snapshot del nombre
  TextColumn get category => text()();
  RealColumn get estimatedPrice => real().withDefault(const Constant(0.0))();
  RealColumn get realPrice => real().nullable()();
  IntColumn get quantityToBuy => integer().withDefault(const Constant(1))();
  IntColumn get quantityBought => integer().nullable()();
  TextColumn get unit => text().withDefault(const Constant('unidad'))();
  BoolColumn get isPurchased => boolean().withDefault(const Constant(false))();
  BoolColumn get isNeeded => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get purchasedAt => dateTime().nullable()();
}

// --- TABLA: price_history ---
class PriceHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  RealColumn get price => real()();
  TextColumn get store => text().nullable()();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();
}

// --- TABLA: budget_entries ---
class BudgetEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get budgetId => integer().references(Budgets, #id)();
  IntColumn get shoppingListId => integer().nullable().references(ShoppingLists, #id)();
  RealColumn get amount => real()();
  TextColumn get description => text().nullable()();
  TextColumn get category => text().nullable()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}
```

---

## 🎨 SISTEMA DE DISEÑO

### Colores — `core/theme/app_colors.dart`

```dart
class AppColors {
  // --- PRIMARIOS ---
  static const Color primary         = Color(0xFF1DB954); // Verde esmeralda
  static const Color primaryDark     = Color(0xFF17A349);
  static const Color primaryLight    = Color(0xFFE8F8EE);
  static const Color primarySurface  = Color(0xFFF0FAF4);

  // --- NEUTROS ---
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundDark  = Color(0xFF111318);
  static const Color surfaceLight    = Color(0xFFFFFFFF);
  static const Color surfaceDark     = Color(0xFF1E2128);
  static const Color cardLight       = Color(0xFFFFFFFF);
  static const Color cardDark        = Color(0xFF252A33);

  // --- TEXTO ---
  static const Color textPrimary     = Color(0xFF0D1117);
  static const Color textSecondary   = Color(0xFF6B7280);
  static const Color textDisabled    = Color(0xFFB0B7C3);
  static const Color textDark        = Color(0xFFF1F5F9);

  // --- SEMÁNTICOS ---
  static const Color success         = Color(0xFF1DB954);
  static const Color warning         = Color(0xFFF59E0B);
  static const Color danger          = Color(0xFFEF4444);
  static const Color info            = Color(0xFF3B82F6);

  // --- CATEGORÍAS (chips y cards) ---
  static const Color catMeat         = Color(0xFFFF6B6B);
  static const Color catDairy        = Color(0xFF74C0FC);
  static const Color catGrains       = Color(0xFFFFD43B);
  static const Color catCleaning     = Color(0xFF69DB7C);
  static const Color catFruits       = Color(0xFFFFA94D);
  static const Color catPersonal     = Color(0xFFDA77F2);
  static const Color catOther        = Color(0xFFADB5BD);

  // --- BORDES ---
  static const Color borderLight     = Color(0xFFE5E7EB);
  static const Color borderDark      = Color(0xFF2E3440);
}
```

### Tema — `core/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      surface: AppColors.surfaceLight,
      background: AppColors.backgroundLight,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
    fontFamily: 'Nunito',

    // --- AppBar ---
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surfaceLight,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),

    // --- Cards ---
    cardTheme: CardThemeData(
      color: AppColors.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight, width: 1),
      ),
    ),

    // --- Botones primarios ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
    ),

    // --- Botones de texto ---
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // --- InputDecoration ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.backgroundLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),

    // --- Bottom Navigation ---
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surfaceLight,
      indicatorColor: AppColors.primaryLight,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),

    // --- Chips ---
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.backgroundLight,
      selectedColor: AppColors.primaryLight,
      labelStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: const BorderSide(color: AppColors.borderLight),
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primary,
      surface: AppColors.surfaceDark,
      background: AppColors.backgroundDark,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    fontFamily: 'Nunito',

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surfaceDark,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderDark, width: 1),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
  );
}
```

---

## 🧱 PATRONES DE CÓDIGO — PLANTILLAS EXACTAS

### Patrón 1: Entidad de dominio

```dart
// features/products/domain/entities/product.dart
import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int? id;
  final String name;
  final String category;
  final String? brand;
  final double estimatedPrice;
  final String unit;
  final String? notes;
  final String? imagePath;
  final int minStock;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    this.id,
    required this.name,
    required this.category,
    this.brand,
    required this.estimatedPrice,
    required this.unit,
    this.notes,
    this.imagePath,
    required this.minStock,
    required this.createdAt,
    required this.updatedAt,
  });

  Product copyWith({
    int? id,
    String? name,
    String? category,
    String? brand,
    double? estimatedPrice,
    String? unit,
    String? notes,
    String? imagePath,
    int? minStock,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      minStock: minStock ?? this.minStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, name, category, brand, estimatedPrice,
    unit, notes, imagePath, minStock, createdAt, updatedAt,
  ];
}
```

### Patrón 2: Repositorio (interfaz + implementación)

```dart
// features/products/domain/repositories/product_repository.dart
abstract class ProductRepository {
  Future<List<Product>> getAllProducts();
  Future<Product?> getProductById(int id);
  Future<int> saveProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(int id);
  Stream<List<Product>> watchAllProducts();
}

// features/products/data/repositories/product_repository_impl.dart
import 'package:injectable/injectable.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDatasource _datasource;

  ProductRepositoryImpl(this._datasource);

  @override
  Future<List<Product>> getAllProducts() async {
    try {
      final rows = await _datasource.getAllProducts();
      return rows.map((r) => r.toEntity()).toList();
    } catch (e) {
      throw DatabaseException(message: e.toString());
    }
  }

  @override
  Stream<List<Product>> watchAllProducts() {
    return _datasource.watchAllProducts().map(
      (rows) => rows.map((r) => r.toEntity()).toList(),
    );
  }

  // ... implementar todos los métodos de la interfaz
}
```

### Patrón 3: UseCase

```dart
// features/products/domain/usecases/get_all_products.dart
import 'package:injectable/injectable.dart';

@lazySingleton
class GetAllProducts {
  final ProductRepository _repository;

  GetAllProducts(this._repository);

  // UseCase simple: retorna Stream para reactividad
  Stream<List<Product>> call() => _repository.watchAllProducts();
}

// features/products/domain/usecases/save_product.dart
@lazySingleton
class SaveProduct {
  final ProductRepository _repository;

  SaveProduct(this._repository);

  Future<int> call(Product product) => _repository.saveProduct(product);
}
```

### Patrón 4: Cubit + State

```dart
// features/products/presentation/cubit/products_state.dart
import 'package:equatable/equatable.dart';

abstract class ProductsState extends Equatable {
  const ProductsState();
  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final String? selectedCategory;
  final String searchQuery;

  const ProductsLoaded({
    required this.products,
    this.selectedCategory,
    this.searchQuery = '',
  });

  List<Product> get filtered {
    var result = products;
    if (selectedCategory != null) {
      result = result.where((p) => p.category == selectedCategory).toList();
    }
    if (searchQuery.isNotEmpty) {
      result = result.where(
        (p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()),
      ).toList();
    }
    return result;
  }

  ProductsLoaded copyWith({
    List<Product>? products,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [products, selectedCategory, searchQuery];
}

class ProductsError extends ProductsState {
  final String message;
  const ProductsError(this.message);
  @override
  List<Object?> get props => [message];
}

// features/products/presentation/cubit/products_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProductsCubit extends Cubit<ProductsState> {
  final GetAllProducts _getAllProducts;
  final SaveProduct _saveProduct;
  final DeleteProduct _deleteProduct;
  final UpdateStock _updateStock;

  ProductsCubit(
    this._getAllProducts,
    this._saveProduct,
    this._deleteProduct,
    this._updateStock,
  ) : super(ProductsInitial());

  void loadProducts() {
    emit(ProductsLoading());
    _getAllProducts().listen(
      (products) => emit(ProductsLoaded(products: products)),
      onError: (e) => emit(ProductsError(e.toString())),
    );
  }

  void filterByCategory(String? category) {
    final current = state;
    if (current is ProductsLoaded) {
      emit(current.copyWith(selectedCategory: category));
    }
  }

  void search(String query) {
    final current = state;
    if (current is ProductsLoaded) {
      emit(current.copyWith(searchQuery: query));
    }
  }

  Future<void> saveProduct(Product product) async {
    try {
      await _saveProduct(product);
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _deleteProduct(id);
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }
}
```

### Patrón 5: Página con BlocBuilder

```dart
// features/products/presentation/pages/products_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ScAppBar(
        title: 'Productos',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/products/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Buscador ---
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ScTextField(
              controller: _searchController,
              hint: 'Buscar producto...',
              prefix: const Icon(Icons.search, size: 20),
              onChanged: (q) => context.read<ProductsCubit>().search(q),
            ),
          ),

          // --- Filtros de categoría ---
          BlocSelector<ProductsCubit, ProductsState, String?>(
            selector: (state) =>
                state is ProductsLoaded ? state.selectedCategory : null,
            builder: (context, selected) {
              return CategoryFilterRow(
                selected: selected,
                onSelected: (cat) =>
                    context.read<ProductsCubit>().filterByCategory(cat),
              );
            },
          ),

          // --- Lista de productos ---
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state is ProductsLoading) {
                  return const ScLoadingWidget();
                }
                if (state is ProductsError) {
                  return ScErrorWidget(message: state.message);
                }
                if (state is ProductsLoaded) {
                  final products = state.filtered;
                  if (products.isEmpty) {
                    return const ScEmptyState(
                      icon: Icons.shopping_basket_outlined,
                      title: 'Sin productos',
                      subtitle: 'Agrega tu primer producto con el botón +',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => ProductCard(
                      product: products[i],
                      onTap: () => context.push('/products/${products[i].id}'),
                      onDelete: () => _confirmDelete(products[i]),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),

      // --- FAB ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/products/new'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }

  void _confirmDelete(Product product) {
    showDialog(
      context: context,
      builder: (_) => ScConfirmationDialog(
        title: 'Eliminar producto',
        message: '¿Eliminar "${product.name}"? Esta acción no se puede deshacer.',
        confirmLabel: 'Eliminar',
        confirmColor: AppColors.danger,
        onConfirm: () => context.read<ProductsCubit>().deleteProduct(product.id!),
      ),
    );
  }
}
```

### Patrón 6: Inyección de dependencias

```dart
// core/di/injection.dart
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async => getIt.init();

// Registrar la DB manualmente antes del init automático:
// getIt.registerSingleton<AppDatabase>(AppDatabase());
```

### Patrón 7: Router

```dart
// core/router/app_router.dart
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainScaffold(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (_, __) => const DashboardPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/products',
            builder: (_, __) => const ProductsPage(),
            routes: [
              GoRoute(path: 'new',    builder: (_, __) => const ProductFormPage()),
              GoRoute(path: ':id',    builder: (_, s)  => ProductFormPage(productId: int.parse(s.pathParameters['id']!))),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/shopping',
            builder: (_, __) => const ShoppingListsPage(),
            routes: [
              GoRoute(path: 'new',     builder: (_, __)  => const ShoppingListFormPage()),
              GoRoute(path: ':id',     builder: (_, s)   => ShoppingDetailPage(listId: int.parse(s.pathParameters['id']!))),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/budget',
            builder: (_, __) => const BudgetsPage(),
            routes: [
              GoRoute(path: 'new',  builder: (_, __)  => const BudgetFormPage()),
              GoRoute(path: ':id',  builder: (_, s)   => BudgetDetailPage(budgetId: int.parse(s.pathParameters['id']!))),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/reports',    builder: (_, __) => const ReportsPage()),
        ]),
      ],
    ),
  ],
);
```

---

## 📱 COMPONENTES COMPARTIDOS — IMPLEMENTACIÓN EXACTA

### ScAppBar

```dart
// shared/widgets/sc_app_bar.dart
class ScAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;

  const ScAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: actions,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => context.pop(),
            )
          : leading,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
```

### ScTextField

```dart
// shared/widgets/sc_text_field.dart
class ScTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final int? maxLines;

  const ScTextField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.prefix,
    this.suffix,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        prefixIcon: prefix,
        suffixIcon: suffix,
      ),
    );
  }
}
```

### ScEmptyState

```dart
// shared/widgets/sc_empty_state.dart
class ScEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ScEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(title, style: AppTextStyles.h3, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
```

### ScPhotoPicker

```dart
// shared/widgets/sc_photo_picker.dart
import 'package:image_picker/image_picker.dart';

class ScPhotoPicker extends StatelessWidget {
  final String? currentImagePath;
  final void Function(String path) onImageSelected;

  const ScPhotoPicker({
    super.key,
    this.currentImagePath,
    required this.onImageSelected,
  });

  Future<void> _pick(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (file != null) onImageSelected(file.path);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: Container(
        width: double.infinity,
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight, width: 1.5),
        ),
        child: currentImagePath != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(currentImagePath!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo_outlined,
                      size: 32, color: AppColors.textSecondary),
                  const SizedBox(height: 8),
                  Text('Agregar foto',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
      ),
    );
  }
}
```

---

## 📦 pubspec.yaml COMPLETO

```yaml
name: smartcart
description: Gestión de compras de supermercado con control de presupuesto.
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'
  flutter: '>=3.22.0'

dependencies:
  flutter:
    sdk: flutter

  # --- Estado ---
  flutter_bloc: ^8.1.5
  equatable: ^2.0.5

  # --- Navegación ---
  go_router: ^14.2.0

  # --- Inyección de dependencias ---
  get_it: ^8.0.0
  injectable: ^2.4.2

  # --- Base de datos ---
  drift: ^2.20.0
  sqlite3_flutter_libs: ^0.5.24
  path_provider: ^2.1.3
  path: ^1.9.0

  # --- Imágenes ---
  image_picker: ^1.1.2
  cached_network_image: ^3.3.1

  # --- Gráficas ---
  fl_chart: ^0.68.0

  # --- Notificaciones ---
  flutter_local_notifications: ^17.2.2

  # --- Utilidades ---
  intl: ^0.19.0
  share_plus: ^10.0.0
  archive: ^3.6.1
  uuid: ^4.4.2

  # --- PDF y Excel ---
  pdf: ^3.11.0
  printing: ^5.13.1
  excel: ^4.0.3

  # --- UI ---
  google_fonts: ^6.2.1
  flutter_svg: ^2.0.10+1
  shimmer: ^3.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.11
  drift_dev: ^2.20.0
  injectable_generator: ^2.6.2

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/
  fonts:
    - family: Nunito
      fonts:
        - asset: assets/fonts/Nunito-Regular.ttf
          weight: 400
        - asset: assets/fonts/Nunito-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Nunito-Bold.ttf
          weight: 700
        - asset: assets/fonts/Nunito-ExtraBold.ttf
          weight: 800
```

---

## 🗺️ ROADMAP DE CONSTRUCCIÓN — ORDEN EXACTO

La IA debe construir en este orden. Completar y probar cada paso antes de avanzar.

```
FASE 0 — Fundación
├── [ ] 1. pubspec.yaml + estructura de carpetas
├── [ ] 2. core/theme/ (colores, estilos, AppTheme)
├── [ ] 3. core/database/ (tablas Drift + generate)
├── [ ] 4. core/di/injection.dart
├── [ ] 5. core/router/app_router.dart
├── [ ] 6. shared/widgets/ (todos los componentes base)
└── [ ] 7. main.dart + app.dart

FASE 1 — Módulo Productos (flujo completo)
├── [ ] 8.  domain/entities/product.dart
├── [ ] 9.  domain/repositories/product_repository.dart
├── [ ] 10. data/datasources/product_local_datasource.dart
├── [ ] 11. data/repositories/product_repository_impl.dart
├── [ ] 12. domain/usecases/ (get, save, delete, update_stock)
├── [ ] 13. presentation/cubit/ (state + cubit)
├── [ ] 14. presentation/pages/products_page.dart
├── [ ] 15. presentation/pages/product_form_page.dart
└── [ ] 16. presentation/widgets/ (product_card, category_chip)

FASE 2 — Módulo Listas de Compra
├── [ ] 17. domain/entities/ (shopping_list + shopping_item)
├── [ ] 18. repositorio + datasource
├── [ ] 19. usecases/ (get, create, add_item, mark_purchased, duplicate, complete)
├── [ ] 20. cubit/ (state + cubit)
├── [ ] 21. pages/ (lists_page + detail_page + form_page)
└── [ ] 22. widgets/ (list_card + item_tile + add_item_bottom_sheet)

FASE 3 — Módulo Presupuestos
├── [ ] 23. domain/entities/ (budget + budget_entry)
├── [ ] 24. repositorio + datasource
├── [ ] 25. usecases/ (get, create, get_summary, add_expense)
├── [ ] 26. cubit/ (state + cubit)
├── [ ] 27. pages/ (budgets_page + detail_page + form_page)
└── [ ] 28. widgets/ (budget_card + progress_ring + category_chart)

FASE 4 — Módulo Inventario
├── [ ] 29. domain/entities/inventory_item.dart
├── [ ] 30. repositorio + datasource
├── [ ] 31. usecases/ (get, update_stock, get_suggestions)
├── [ ] 32. cubit/ (state + cubit)
├── [ ] 33. pages/inventory_page.dart
└── [ ] 34. widgets/ (item_card + stock_adjuster)

FASE 5 — Dashboard
├── [ ] 35. dashboard_cubit.dart (consolida data de todos los módulos)
├── [ ] 36. dashboard_page.dart
└── [ ] 37. widgets/ (budget_summary_card + recent_list_card + restock_alert_card)

FASE 6 — Reportes
├── [ ] 38. domain/entities/ (monthly_report + price_history)
├── [ ] 39. repositorio + datasource (queries agregados en Drift)
├── [ ] 40. usecases/ (monthly_spending + category_breakdown + price_history)
├── [ ] 41. cubit/ (state + cubit)
├── [ ] 42. pages/reports_page.dart
└── [ ] 43. widgets/ (bar_chart + donut_chart + price_trend)

FASE 7 — Funcionalidades transversales
├── [ ] 44. flutter_local_notifications (notificaciones de presupuesto y reposición)
├── [ ] 45. Exportar PDF (reporte mensual con pdf + printing)
├── [ ] 46. Compartir lista (share_plus como texto plano formateado)
├── [ ] 47. Backup ZIP (archive + path_provider)
└── [ ] 48. Límites versión gratuita (1 presupuesto activo, 3 listas activas)
```

---

## ⚠️ REGLAS ANTI-ERROR

### Errores de arquitectura que debes evitar:
- ❌ NO llames a métodos de base de datos directamente desde la UI o Cubits
- ❌ NO uses `BuildContext` dentro de un Cubit
- ❌ NO hagas `emit()` después de `close()` — siempre verifica `!isClosed`
- ❌ NO uses `setState` dentro de BlocBuilder
- ❌ NO pongas lógica de negocio en los modelos Drift (solo mapeo)
- ❌ NO uses `Navigator.push` — usa siempre `context.push()` de GoRouter

### Errores de Drift que debes evitar:
- ❌ NO olvides ejecutar `flutter pub run build_runner build` tras cambiar tablas
- ❌ NO hagas queries dentro de transacciones sin `await`
- ❌ NO uses `.get()` cuando necesitas reactividad — usa `.watch()`
- ✅ Para relaciones: usa `select().join()` con `innerJoin` o `leftOuterJoin`

### Errores de UI que debes evitar:
- ❌ NO uses `Expanded` fuera de `Row`, `Column` o `Flex`
- ❌ NO anides dos `SingleChildScrollView` con el mismo eje
- ❌ NO uses `ListView` dentro de `Column` sin `shrinkWrap: true` + `NeverScrollableScrollPhysics`
- ❌ NO uses `MediaQuery.of(context)` en initState — usa en build
- ✅ Siempre envuelve `BottomSheet` con `SafeArea` + `Padding(bottom: MediaQuery.viewInsetsOf(context).bottom)`

### Errores de estado que debes evitar:
- ❌ NO mutes listas o mapas en el State — siempre crea nuevas instancias
- ❌ NO extiendas de una misma clase base con campos mutable
- ✅ Usa `List.from()` o spread `[...list]` para copiar listas en copyWith

---

## 🔒 ALMACENAMIENTO SEGURO

```dart
// Configuración de la base de datos con cifrado
// En database.dart usar drift con sqlite3 estándar.
// Para cifrado futuro, el repositorio abstrae la implementación,
// por lo que se puede intercambiar sin cambiar el código de negocio.

// Guardar imágenes de forma segura:
Future<String> saveImageLocally(String sourcePath, int productId) async {
  final appDir = await getApplicationDocumentsDirectory();
  final imagesDir = Directory('${appDir.path}/product_images');
  if (!await imagesDir.exists()) await imagesDir.create(recursive: true);
  final fileName = 'product_${productId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
  final destinationPath = '${imagesDir.path}/$fileName';
  await File(sourcePath).copy(destinationPath);
  return destinationPath;
}
```

---

## 📊 LÓGICA DE NEGOCIO CLAVE

### Cálculo de progreso de presupuesto

```dart
// En BudgetSummary entity:
double get spentAmount => entries.fold(0.0, (sum, e) => sum + e.amount);
double get remainingAmount => totalAmount - spentAmount;
double get progressPercent => (spentAmount / totalAmount).clamp(0.0, 1.0);
bool get isOverBudget => spentAmount > totalAmount;
bool get isNearLimit => progressPercent >= 0.8;

String get projection {
  final daysTotal = endDate.difference(startDate).inDays;
  final daysPassed = DateTime.now().difference(startDate).inDays;
  if (daysPassed == 0) return 'Sin datos aún';
  final dailyRate = spentAmount / daysPassed;
  final projected = dailyRate * daysTotal;
  return 'Proyectado: \$${projected.toStringAsFixed(2)}';
}
```

### Sugerencias de reposición

```dart
// En GetRestockSuggestions usecase:
Stream<List<InventoryItem>> call() {
  return _repository.watchInventory().map(
    (items) => items
        .where((item) => item.currentStock <= item.product.minStock)
        .toList()
      ..sort((a, b) => a.currentStock.compareTo(b.currentStock)),
  );
}
```

### Límites de versión gratuita

```dart
// En FreeVersionGuard (usecase compartido):
class FreeVersionGuard {
  static const int maxActiveBudgets = 1;
  static const int maxActiveLists   = 3;

  Future<bool> canCreateBudget(BudgetRepository repo) async {
    final active = await repo.countActiveBudgets();
    return active < maxActiveBudgets;
  }

  Future<bool> canCreateList(ShoppingRepository repo) async {
    final active = await repo.countActiveLists();
    return active < maxActiveLists;
  }
}
// Usar este guard en los Cubits antes de crear, mostrando un dialog
// que explica el límite y ofrece archivar listas/presupuestos existentes.
```

---

## 🏁 CHECKLIST FINAL ANTES DE ENTREGAR

```
[ ] La app compila sin warnings ni errores con `flutter analyze`
[ ] Cada módulo tiene su datasource, repositorio, usecases, cubit y UI completos
[ ] El router tiene todas las rutas definidas y sin conflictos
[ ] Los formularios tienen validación en todos los campos requeridos
[ ] Las pantallas vacías muestran ScEmptyState con mensaje claro
[ ] Los errores muestran ScErrorWidget con opción de reintentar
[ ] El dashboard muestra resumen real de datos de todos los módulos
[ ] Las notificaciones se programan al crear una lista con fecha objetivo
[ ] Los límites de la versión gratuita están activos y muestran mensaje claro
[ ] El tema dark/light funciona correctamente en todas las pantallas
[ ] Las imágenes se guardan en el directorio correcto y se cargan con File()
[ ] Los números de dinero usan NumberFormat.currency(locale: 'es_DO', symbol: 'RD\$')
[ ] Las fechas se muestran en español con DateFormat('d \'de\' MMMM, yyyy', 'es')
[ ] No hay `print()` en producción — usar logger o eliminar
[ ] El backup ZIP incluye la DB y la carpeta de imágenes
```

---

*SmartCart · Prompt v1.0 · Generado para construcción con IA · Clean Architecture + Drift + BLoC + GoRouter*
