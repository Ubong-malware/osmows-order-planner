import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Menu tab: lists every food item and its cost from the database.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<FoodItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _db.changes.addListener(_loadItems);
    _loadItems();
  }

  @override
  void dispose() {
    _db.changes.removeListener(_loadItems);
    super.dispose();
  }

  /// Reads the menu from SQLite and refreshes the list.
  Future<void> _loadItems() async {
    final items = await _db.getFoodItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty) {
      return const Center(child: Text('No menu items yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final showHeader = index == 0 || _items[index - 1].category != item.category;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) _CategoryHeader(title: item.category),
            Card(
              child: ListTile(
                title: Text(item.name),
                trailing: Text(
                  formatMoney(item.cost),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.osmowsRed,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Small red label shown above the first item of each category.
class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppTheme.osmowsRed,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
