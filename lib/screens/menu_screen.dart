import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/brand_logo.dart';
import '../widgets/food_item_dialog.dart';

/// Menu tab: lists every food item and its cost, and lets the user add,
/// edit (tap an item) and delete items.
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

  /// Opens the add/edit dialog and writes the result to the database.
  Future<void> _addOrEditItem([FoodItem? existing]) async {
    final result = await showFoodItemDialog(context, existing: existing);
    if (result == null) return;
    try {
      if (existing == null) {
        await _db.insertFoodItem(result);
        _showMessage('Added ${result.name}.');
      } else {
        await _db.updateFoodItem(result);
        _showMessage('Updated ${result.name}.');
      }
    } on DatabaseException catch (error) {
      _showMessage(
        error.isUniqueConstraintError()
            ? 'An item called "${result.name}" already exists.'
            : 'Could not save the item: $error',
      );
    }
  }

  /// Asks for confirmation, then deletes the item.
  Future<void> _deleteItem(FoodItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        content: const Text(
          'It will be removed from the menu. Order plans that already include '
          'it keep it as saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _db.deleteFoodItem(item.id!);
    _showMessage('Deleted ${item.name}.');
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEditItem(),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty) {
      return const Center(child: Text('No menu items yet. Tap "Add item".'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      // Row 0 is the brand header; menu items start at row 1.
      itemCount: _items.length + 1,
      itemBuilder: (context, row) {
        if (row == 0) return const BrandHeader();
        final index = row - 1;
        final item = _items[index];
        final showHeader = index == 0 || _items[index - 1].category != item.category;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) _CategoryHeader(title: item.category),
            Card(
              child: ListTile(
                title: Text(item.name),
                onTap: () => _addOrEditItem(item),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatMoney(item.cost),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.osmowsRed,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete ${item.name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteItem(item),
                    ),
                  ],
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
