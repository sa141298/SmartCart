class AppConstants {
  AppConstants._();

  static const String appName = 'SmartCart';

  // --- Rutas ---
  static const String routeDashboard = '/';
  static const String routeProducts = '/products';
  static const String routeProductsNew = '/products/new';
  static const String routeShopping = '/shopping';
  static const String routeShoppingNew = '/shopping/new';
  static const String routeBudget = '/budget';
  static const String routeBudgetNew = '/budget/new';
  static const String routeReports = '/reports';

  // --- Límites versión gratuita ---
  static const int maxActiveBudgets = 1;
  static const int maxActiveLists = 3;

  // --- Base de datos ---
  static const String dbName = 'smartcart.db';

  // --- Almacenamiento de imágenes ---
  static const String productImagesDir = 'product_images';

  // --- Unidades comunes ---
  static const List<String> commonUnits = [
    'unidad',
    'kg',
    'g',
    'lb',
    'litro',
    'ml',
    'paquete',
    'docena',
  ];
}
