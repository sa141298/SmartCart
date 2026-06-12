import 'package:smartcart/shared/models/product_unit.dart';
export 'package:smartcart/shared/models/product_unit.dart';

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

  // --- Unidades ---
  static const List<ProductUnit> productUnits = [
    // Más usados
    ProductUnit(name: 'Unidad', abbr: 'UND', type: 'Conteo', description: 'Cualquier artículo individual'),
    ProductUnit(name: 'Libra', abbr: 'lb', type: 'Peso', description: 'Carne, arroz, habichuelas'),
    // Peso
    ProductUnit(name: 'Kilogramo', abbr: 'kg', type: 'Peso', description: 'Carne, pollo, queso, frutas, vegetales'),
    ProductUnit(name: 'Gramo', abbr: 'g', type: 'Peso', description: 'Especias, embutidos, snacks'),
    ProductUnit(name: 'Onza', abbr: 'oz', type: 'Peso', description: 'Quesos, embutidos, importados'),
    // Volumen
    ProductUnit(name: 'Litro', abbr: 'L', type: 'Volumen', description: 'Leche, jugos, aceite, refrescos'),
    ProductUnit(name: 'Mililitro', abbr: 'ml', type: 'Volumen', description: 'Bebidas pequeñas, salsas, medicamentos'),
    ProductUnit(name: 'Galón', abbr: 'gal', type: 'Volumen', description: 'Aceite, detergente a granel'),
    // Conteo
    ProductUnit(name: 'Docena', abbr: 'DOC', type: 'Conteo', description: 'Huevos, pan de agua'),
    ProductUnit(name: 'Paquete', abbr: 'PQT', type: 'Conteo', description: 'Pasta, galletas, pañales'),
    ProductUnit(name: 'Bolsa', abbr: 'BLS', type: 'Conteo', description: 'Arroz, azúcar, harina'),
    ProductUnit(name: 'Lata', abbr: 'LTA', type: 'Conteo', description: 'Atún, leche evaporada, tomate'),
    ProductUnit(name: 'Frasco', abbr: 'FCO', type: 'Conteo', description: 'Mermelada, mayonesa, mostaza'),
    ProductUnit(name: 'Rollo', abbr: 'RLL', type: 'Conteo', description: 'Papel higiénico, papel toalla'),
    ProductUnit(name: 'Sobre', abbr: 'SOB', type: 'Conteo', description: 'Gelatina, levadura, sopas'),
    ProductUnit(name: 'Par', abbr: 'PAR', type: 'Conteo', description: 'Medias, guantes de cocina'),
  ];
}
