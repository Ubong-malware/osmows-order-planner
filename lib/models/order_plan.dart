import '../utils/budget.dart';
import '../utils/formatters.dart';
import 'food_item.dart';

/// One food item inside a saved order plan. The name and cost are copied
/// at save time, so a plan stays accurate even if the menu item is later
/// edited or deleted.
class OrderPlanItem {
  const OrderPlanItem({
    this.foodItemId,
    required this.name,
    required this.cost,
  });

  /// Builds a plan line from a current menu item.
  factory OrderPlanItem.fromFoodItem(FoodItem item) =>
      OrderPlanItem(foodItemId: item.id, name: item.name, cost: item.cost);

  /// Link back to the menu item; null if that item was deleted.
  final int? foodItemId;
  final String name;
  final double cost;

  /// Column map for the `order_plan_items` table.
  Map<String, Object?> toMap(int planId) => {
        'plan_id': planId,
        'food_item_id': foodItemId,
        'item_name': name,
        'item_cost': cost,
      };

  factory OrderPlanItem.fromMap(Map<String, Object?> map) => OrderPlanItem(
        foodItemId: map['food_item_id'] as int?,
        name: map['item_name'] as String,
        cost: (map['item_cost'] as num).toDouble(),
      );
}

/// A saved plan: a date, the daily target cost, and the chosen items.
/// Stored across the `order_plans` and `order_plan_items` tables.
class OrderPlan {
  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCost,
    required this.items,
  });

  final int? id;
  final DateTime date;
  final double targetCost;
  final List<OrderPlanItem> items;

  /// Sum of all item costs, rounded to cents.
  double get totalCost => sumCosts(items.map((item) => item.cost));

  /// Column map for the `order_plans` row (items are saved separately).
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'plan_date': toDateKey(date),
        'target_cost': targetCost,
      };

  /// Builds a plan from its `order_plans` row plus its item rows.
  factory OrderPlan.fromMap(Map<String, Object?> map, List<OrderPlanItem> items) => OrderPlan(
        id: map['id'] as int?,
        date: fromDateKey(map['plan_date'] as String),
        targetCost: (map['target_cost'] as num).toDouble(),
        items: items,
      );

  OrderPlan copyWith({int? id, DateTime? date, double? targetCost, List<OrderPlanItem>? items}) =>
      OrderPlan(
        id: id ?? this.id,
        date: date ?? this.date,
        targetCost: targetCost ?? this.targetCost,
        items: items ?? this.items,
      );
}
