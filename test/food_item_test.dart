import 'package:flutter_test/flutter_test.dart';
import 'package:osmows_order_planner/data/seed_items.dart';
import 'package:osmows_order_planner/models/food_item.dart';

void main() {
  test('FoodItem survives a round trip through a database map', () {
    const item = FoodItem(id: 3, name: 'Falafel Wrap', cost: 9.49, category: 'Wraps');
    final copy = FoodItem.fromMap(item.toMap());

    expect(copy.id, 3);
    expect(copy.name, 'Falafel Wrap');
    expect(copy.cost, 9.49);
    expect(copy.category, 'Wraps');
  });

  test('toMap leaves out id for new items so SQLite assigns one', () {
    const item = FoodItem(name: 'Baklava', cost: 3.49, category: 'Desserts');
    expect(item.toMap().containsKey('id'), isFalse);
  });

  test('Seed menu has at least 20 unique, priced items in known categories', () {
    expect(seedFoodItems.length, greaterThanOrEqualTo(20));
    expect(seedFoodItems.map((i) => i.name).toSet().length, seedFoodItems.length);
    for (final item in seedFoodItems) {
      expect(item.cost, greaterThan(0));
      expect(menuCategories, contains(item.category));
    }
  });
}
