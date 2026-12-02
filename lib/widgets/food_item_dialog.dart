import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/seed_items.dart';
import '../models/food_item.dart';
import '../utils/budget.dart';

/// Opens a form for adding a new item, or editing [existing] if given.
/// Returns the filled-in item, or null if the user cancels.
Future<FoodItem?> showFoodItemDialog(BuildContext context, {FoodItem? existing}) {
  return showDialog<FoodItem>(
    context: context,
    builder: (context) => _FoodItemDialog(existing: existing),
  );
}

class _FoodItemDialog extends StatefulWidget {
  const _FoodItemDialog({this.existing});

  final FoodItem? existing;

  @override
  State<_FoodItemDialog> createState() => _FoodItemDialogState();
}

class _FoodItemDialogState extends State<_FoodItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _costController;
  late String _category;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _costController = TextEditingController(
      text: existing == null ? '' : existing.cost.toStringAsFixed(2),
    );
    _category = existing?.category ?? menuCategories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  /// Validates the form and closes the dialog with the resulting item.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final item = FoodItem(
      id: widget.existing?.id,
      name: _nameController.text.trim(),
      cost: parseTargetCost(_costController.text)!,
      category: _category,
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit food item' : 'Add food item'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(labelText: 'Cost', prefixText: r'$ '),
                // Same parser as the target cost: positive number, max 2 decimals.
                validator: (value) =>
                    parseTargetCost(value ?? '') == null ? 'Enter a cost above \$0' : null,
              ),
              const SizedBox(height: 12),
              Text('Category', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final category in menuCategories)
                    ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
