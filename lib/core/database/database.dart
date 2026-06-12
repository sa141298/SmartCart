import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:smartcart/core/constants/app_constants.dart';

part 'database.g.dart';

// --- TABLA: products ---
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get category => text()();
  TextColumn get brand => text().nullable()();
  RealColumn get estimatedPrice => real().withDefault(const Constant(0.0))();
  TextColumn get unit => text().withDefault(const Constant('unidad'))();
  TextColumn get notes => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  IntColumn get minStock => integer().withDefault(const Constant(1))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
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
  TextColumn get period => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// --- TABLA: shopping_lists ---
class ShoppingLists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get type => text()();
  IntColumn get budgetId => integer().nullable().references(Budgets, #id)();
  TextColumn get status => text().withDefault(const Constant('active'))();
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
  TextColumn get productName => text()();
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

// --- TABLA: categories ---
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get displayName => text()();
  IntColumn get colorValue => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

// --- TABLA: purchase_history ---
class PurchaseHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer().references(ShoppingLists, #id)();
  TextColumn get listName => text().withLength(min: 1, max: 80)();
  RealColumn get totalAmount => real()();
  DateTimeColumn get purchasedAt => dateTime().withDefault(currentDateAndTime)();
}

// --- TABLA: purchase_history_items ---
class PurchaseHistoryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get purchaseHistoryId => integer().references(PurchaseHistory, #id)();
  TextColumn get productName => text()();
  TextColumn get category => text()();
  IntColumn get quantityBought => integer()();
  RealColumn get realPrice => real()();
  RealColumn get lineTotal => real()();
}

@DriftDatabase(
  tables: [
    Products,
    Inventory,
    Budgets,
    ShoppingLists,
    ShoppingItems,
    PriceHistory,
    Categories,
    PurchaseHistory,
    PurchaseHistoryItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(categories);
          }
          if (from < 3) {
            await m.createTable(purchaseHistory);
            await m.createTable(purchaseHistoryItems);
          }
          if (from < 4) {
            await m.addColumn(products, products.isDefault);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.dbName));
    return NativeDatabase.createInBackground(file);
  });
}
