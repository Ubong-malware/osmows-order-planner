import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import 'seed_items.dart';

/// Owns the app's single SQLite database: creates the tables, seeds the
/// menu on first launch, and runs every query the screens need.
class DatabaseHelper {
  DatabaseHelper._();

  /// Shared instance so the whole app uses one open connection.
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'osmows_planner.db';
  // v1: food_items. v2: order_plans + order_plan_items.
  static const int _dbVersion = 2;

  static const String foodItemsTable = 'food_items';
  static const String orderPlansTable = 'order_plans';
  static const String orderPlanItemsTable = 'order_plan_items';

  /// Bumped after every write so screens can listen and reload their data.
  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  Future<Database>? _database;

  /// Opens the database the first time it is needed, then reuses it.
  /// The Future is cached so two screens asking at once share one open call.
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Runs once after install: builds the schema and seeds the menu.
  Future<void> _onCreate(Database db, int version) async {
    await _createFoodItemsTable(db);
    await _seedFoodItems(db);
    await _createOrderPlanTables(db);
  }

  /// Migrates an older install without losing its data.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createOrderPlanTables(db);
    }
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

  /// One row per plan (one plan per date), plus one row per chosen item.
  /// Deleting a plan cascades to its items; deleting a menu item only
  /// clears the link, so old plans keep their copied name and cost.
  Future<void> _createOrderPlanTables(Database db) async {
    await db.execute('''
      CREATE TABLE $orderPlansTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date TEXT NOT NULL UNIQUE,
        target_cost REAL NOT NULL CHECK (target_cost > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE $orderPlanItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL
          REFERENCES $orderPlansTable(id) ON DELETE CASCADE,
        food_item_id INTEGER
          REFERENCES $foodItemsTable(id) ON DELETE SET NULL,
        item_name TEXT NOT NULL,
        item_cost REAL NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_plan_items_plan ON $orderPlanItemsTable(plan_id)',
    );
  }

  /// Inserts all seed items in one batch so first launch stays fast.
  Future<void> _seedFoodItems(Database db) async {
    final batch = db.batch();
    for (final item in seedFoodItems) {
      batch.insert(foodItemsTable, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  /// Tells listening screens that data changed.
  void _notifyChanged() => changes.value++;

  // ---------------------------------------------------------------------------
  // Food items
  // ---------------------------------------------------------------------------

  /// Returns every menu item, grouped by category then sorted by name.
  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows = await db.query(foodItemsTable, orderBy: 'category, name');
    return rows.map(FoodItem.fromMap).toList();
  }

  /// Adds a new menu item and returns its id.
  /// Throws a [DatabaseException] if the name is already used.
  Future<int> insertFoodItem(FoodItem item) async {
    final db = await database;
    final id = await db.insert(foodItemsTable, item.toMap()..remove('id'));
    _notifyChanged();
    return id;
  }

  /// Saves changes to an existing menu item. Already-saved plans keep the
  /// name and cost they were saved with.
  Future<void> updateFoodItem(FoodItem item) async {
    final db = await database;
    await db.update(
      foodItemsTable,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    _notifyChanged();
  }

  /// Removes a menu item. Plans that used it keep their copied line
  /// (the foreign key is set to NULL instead of deleting plan rows).
  Future<void> deleteFoodItem(int id) async {
    final db = await database;
    await db.delete(foodItemsTable, where: 'id = ?', whereArgs: [id]);
    _notifyChanged();
  }

  // ---------------------------------------------------------------------------
  // Order plans
  // ---------------------------------------------------------------------------

  /// Inserts a new plan, or updates it if [plan] already has an id.
  /// The plan row and its item rows are written in one transaction, so a
  /// failure never leaves a plan with half its items. Returns the plan id.
  Future<int> saveOrderPlan(OrderPlan plan) async {
    final db = await database;
    final planId = await db.transaction((txn) async {
      int id;
      if (plan.id == null) {
        id = await txn.insert(orderPlansTable, plan.toMap());
      } else {
        id = plan.id!;
        await txn.update(
          orderPlansTable,
          plan.toMap(),
          where: 'id = ?',
          whereArgs: [id],
        );
        // Simplest correct update: replace the item rows.
        await txn.delete(orderPlanItemsTable, where: 'plan_id = ?', whereArgs: [id]);
      }
      final batch = txn.batch();
      for (final item in plan.items) {
        batch.insert(orderPlanItemsTable, item.toMap(id));
      }
      await batch.commit(noResult: true);
      return id;
    });
    _notifyChanged();
    return planId;
  }

  /// Deletes a plan; its item rows are removed by ON DELETE CASCADE.
  Future<void> deleteOrderPlan(int id) async {
    final db = await database;
    await db.delete(orderPlansTable, where: 'id = ?', whereArgs: [id]);
    _notifyChanged();
  }

  /// Returns the plan saved for [date], or null if there isn't one.
  Future<OrderPlan?> getOrderPlanByDate(DateTime date) async {
    final db = await database;
    final rows = await db.query(
      orderPlansTable,
      where: 'plan_date = ?',
      whereArgs: [toDateKey(date)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return OrderPlan.fromMap(rows.first, await _getPlanItems(db, rows.first['id'] as int));
  }

  /// Returns every saved plan, newest date first, each with its items.
  Future<List<OrderPlan>> getOrderPlans() async {
    final db = await database;
    final planRows = await db.query(orderPlansTable, orderBy: 'plan_date DESC');
    if (planRows.isEmpty) return [];

    // Load all item rows in one query, then group them by plan id.
    final itemRows = await db.query(orderPlanItemsTable, orderBy: 'id');
    final itemsByPlan = <int, List<OrderPlanItem>>{};
    for (final row in itemRows) {
      itemsByPlan
          .putIfAbsent(row['plan_id'] as int, () => [])
          .add(OrderPlanItem.fromMap(row));
    }
    return planRows
        .map((row) => OrderPlan.fromMap(row, itemsByPlan[row['id'] as int] ?? []))
        .toList();
  }

  Future<List<OrderPlanItem>> _getPlanItems(DatabaseExecutor db, int planId) async {
    final rows = await db.query(
      orderPlanItemsTable,
      where: 'plan_id = ?',
      whereArgs: [planId],
      orderBy: 'id',
    );
    return rows.map(OrderPlanItem.fromMap).toList();
  }
}
