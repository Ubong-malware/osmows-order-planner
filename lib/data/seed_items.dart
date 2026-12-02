import '../models/food_item.dart';

/// Menu categories, in the order they are shown in the app.
const List<String> menuCategories = [
  'On The Rocks',
  'Wraps',
  'Plates & Poutine',
  'Salads',
  'Sides',
  'Desserts',
  'Drinks',
];

/// Osmow's-style menu inserted into the database the first time the app runs.
/// Prices are made up for the assignment.
const List<FoodItem> seedFoodItems = [
  FoodItem(name: 'Chicken On The Rocks', cost: 15.49, category: 'On The Rocks'),
  FoodItem(name: 'Beef On The Rocks', cost: 15.99, category: 'On The Rocks'),
  FoodItem(name: 'Mixed On The Rocks', cost: 16.49, category: 'On The Rocks'),
  FoodItem(name: 'Falafel On The Rocks', cost: 13.99, category: 'On The Rocks'),
  FoodItem(name: 'Chicken Shawarma Wrap', cost: 10.49, category: 'Wraps'),
  FoodItem(name: 'Beef Shawarma Wrap', cost: 10.99, category: 'Wraps'),
  FoodItem(name: 'Mixed Shawarma Wrap', cost: 11.49, category: 'Wraps'),
  FoodItem(name: 'Falafel Wrap', cost: 9.49, category: 'Wraps'),
  FoodItem(name: 'Chicken Shawarma Plate', cost: 16.99, category: 'Plates & Poutine'),
  FoodItem(name: 'Beef Shawarma Plate', cost: 17.49, category: 'Plates & Poutine'),
  FoodItem(name: 'Chicken Shawarma Poutine', cost: 12.99, category: 'Plates & Poutine'),
  FoodItem(name: 'Fattoush Salad', cost: 7.99, category: 'Salads'),
  FoodItem(name: 'Chicken Shawarma Salad', cost: 13.49, category: 'Salads'),
  FoodItem(name: 'Seasoned Fries', cost: 4.49, category: 'Sides'),
  FoodItem(name: 'Garlic Potatoes', cost: 4.99, category: 'Sides'),
  FoodItem(name: 'Hummus & Pita', cost: 5.99, category: 'Sides'),
  FoodItem(name: 'Lentil Soup', cost: 4.49, category: 'Sides'),
  FoodItem(name: 'Extra Garlic Sauce', cost: 1.29, category: 'Sides'),
  FoodItem(name: 'Baklava', cost: 3.49, category: 'Desserts'),
  FoodItem(name: 'Rice Pudding', cost: 3.99, category: 'Desserts'),
  FoodItem(name: 'Canned Pop', cost: 1.99, category: 'Drinks'),
  FoodItem(name: 'Bottled Water', cost: 1.79, category: 'Drinks'),
  FoodItem(name: 'Ayran Yogurt Drink', cost: 2.99, category: 'Drinks'),
];
