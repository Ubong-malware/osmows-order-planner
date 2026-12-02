/// A menu item and its price, stored as one row in the `food_items` table.
class FoodItem {
  const FoodItem({
    this.id,
    required this.name,
    required this.cost,
    required this.category,
  });

  /// Database primary key; null until the item has been inserted.
  final int? id;
  final String name;
  final double cost;
  final String category;

  /// Converts this item into a column → value map for sqflite.
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'cost': cost,
        'category': category,
      };

  /// Builds an item from a database row returned by sqflite.
  factory FoodItem.fromMap(Map<String, Object?> map) => FoodItem(
        id: map['id'] as int?,
        name: map['name'] as String,
        cost: (map['cost'] as num).toDouble(),
        category: map['category'] as String,
      );

  /// Returns a copy with the given fields replaced (used when editing).
  FoodItem copyWith({int? id, String? name, double? cost, String? category}) => FoodItem(
        id: id ?? this.id,
        name: name ?? this.name,
        cost: cost ?? this.cost,
        category: category ?? this.category,
      );
}
