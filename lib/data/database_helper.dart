import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_items.dart';

/// Owns the app's single SQLite database: creates the tables, seeds the
/// menu on first launch, and runs every query the screens need.
class DatabaseHelper {
  DatabaseHelper._();

  /// Shared instance so the whole app uses one open connection.
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'osmows_planner.db';
  static const int _dbVersion = 1;

  static const String foodItemsTable = 'food_items';

  /// Bumped after every write so screens can listen and reload their data.
  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  Database? _database;

  /// Opens the database the first time it is needed, then reuses it.
  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  /// Runs once after install: builds the schema and seeds the menu.
  Future<void> _onCreate(Database db, int version) async {
    await _createFoodItemsTable(db);
    await _seedFoodItems(db);
  }

  Future<void> _createFoodItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $foodItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        cost REAL NOT NULL CHECK (cost > 0),
        category TEXT NOT NULL
      )
    ''');
  }

  /// Inserts all seed items in one batch so first launch stays fast.
  Future<void> _seedFoodItems(Database db) async {
    final batch = db.batch();
    for (final item in seedFoodItems) {
      batch.insert(foodItemsTable, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // Food items
  // ---------------------------------------------------------------------------

  /// Returns every menu item, grouped by category then sorted by name.
  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows = await db.query(foodItemsTable, orderBy: 'category, name');
    return rows.map(FoodItem.fromMap).toList();
  }
}
