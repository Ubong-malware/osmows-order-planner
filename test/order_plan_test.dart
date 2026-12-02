import 'package:flutter_test/flutter_test.dart';
import 'package:osmows_order_planner/models/food_item.dart';
import 'package:osmows_order_planner/models/order_plan.dart';

void main() {
  const wrap = FoodItem(id: 5, name: 'Chicken Shawarma Wrap', cost: 10.49, category: 'Wraps');
  const pop = FoodItem(id: 21, name: 'Canned Pop', cost: 1.99, category: 'Drinks');

  test('OrderPlan totals its items and stores the date as yyyy-MM-dd', () {
    final plan = OrderPlan(
      date: DateTime(2026, 12, 3),
      targetCost: 15,
      items: [OrderPlanItem.fromFoodItem(wrap), OrderPlanItem.fromFoodItem(pop)],
    );

    expect(plan.totalCost, 12.48);
    expect(plan.toMap()['plan_date'], '2026-12-03');
    expect(plan.toMap().containsKey('id'), isFalse);
  });

  test('OrderPlan and its items rebuild from database rows', () {
    final itemRow = OrderPlanItem.fromFoodItem(wrap).toMap(7);
    expect(itemRow['plan_id'], 7);

    final plan = OrderPlan.fromMap(
      {'id': 7, 'plan_date': '2026-12-03', 'target_cost': 20.0},
      [OrderPlanItem.fromMap(itemRow)],
    );

    expect(plan.id, 7);
    expect(plan.date, DateTime(2026, 12, 3));
    expect(plan.items.single.name, 'Chicken Shawarma Wrap');
    expect(plan.items.single.foodItemId, 5);
  });

  test('Plan items keep their copied name and cost if the menu item is gone', () {
    final item = OrderPlanItem.fromMap(
      {'food_item_id': null, 'item_name': 'Old Special', 'item_cost': 8.5},
    );
    expect(item.foodItemId, isNull);
    expect(item.cost, 8.5);
  });
}
