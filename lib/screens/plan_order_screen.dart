import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../theme/app_theme.dart';
import '../utils/budget.dart';
import '../utils/formatters.dart';

/// Plan tab: the user enters a daily target cost, picks a date, ticks menu
/// items (never going over the target), and saves them as an order plan.
/// When [existingPlan] is given, the screen edits that plan instead.
class PlanOrderScreen extends StatefulWidget {
  const PlanOrderScreen({super.key, this.existingPlan});

  /// Plan being edited, or null when creating a new one.
  final OrderPlan? existingPlan;

  @override
  State<PlanOrderScreen> createState() => _PlanOrderScreenState();
}

class _PlanOrderScreenState extends State<PlanOrderScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _targetController = TextEditingController();

  List<FoodItem> _menu = [];
  final Set<int> _selectedIds = {};
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  bool _loading = true;
  bool _saving = false;
  bool _prefilled = false;

  bool get _isEditing => widget.existingPlan != null;

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    if (plan != null) {
      _targetController.text = plan.targetCost.toStringAsFixed(2);
      _selectedDate = plan.date;
    }
    _db.changes.addListener(_loadMenu);
    _loadMenu();
  }

  @override
  void dispose() {
    _db.changes.removeListener(_loadMenu);
    _targetController.dispose();
    super.dispose();
  }

  /// Loads the menu and drops any selected items that no longer exist.
  Future<void> _loadMenu() async {
    final items = await _db.getFoodItems();
    if (!mounted) return;
    setState(() {
      _menu = items;
      _selectedIds.removeWhere((id) => !items.any((item) => item.id == id));
      _loading = false;
    });
    _prefillFromExistingPlan();
  }

  /// In edit mode, ticks the plan's items once the menu has loaded.
  /// Items deleted from the menu since saving can't be re-selected.
  void _prefillFromExistingPlan() {
    final plan = widget.existingPlan;
    if (plan == null || _prefilled) return;
    _prefilled = true;

    final menuIds = _menu.map((item) => item.id).toSet();
    final ids = plan.items
        .map((item) => item.foodItemId)
        .whereType<int>()
        .where(menuIds.contains);
    setState(() => _selectedIds.addAll(ids));

    final missing = plan.items.length - ids.length;
    if (missing > 0) {
      _showMessage('$missing item(s) in this plan are no longer on the menu and were removed.');
    }
  }

  double? get _target => parseTargetCost(_targetController.text);

  List<FoodItem> get _selectedItems =>
      _menu.where((item) => _selectedIds.contains(item.id)).toList();

  double get _total => sumCosts(_selectedItems.map((item) => item.cost));

  bool get _isOverTarget {
    final target = _target;
    return target != null && _total > target;
  }

  /// Opens the date picker and stores the chosen day.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = DateUtils.dateOnly(picked));
    }
  }

  /// Selects or unselects an item, refusing any selection that would
  /// make the total go over the target cost.
  void _toggleItem(FoodItem item, bool selected) {
    if (!selected) {
      setState(() => _selectedIds.remove(item.id));
      return;
    }

    final target = _target;
    if (target == null) {
      _showMessage('Enter a target cost first.');
      return;
    }
    if (!fitsBudget(currentTotal: _total, itemCost: item.cost, target: target)) {
      final over = roundToCents(_total + item.cost - target);
      _showMessage(
        'Can\'t add ${item.name}: total would be ${formatMoney(_total + item.cost)}, '
        '${formatMoney(over)} over your ${formatMoney(target)} target.',
        isError: true,
      );
      return;
    }
    setState(() => _selectedIds.add(item.id!));
  }

  void _clearSelection() => setState(_selectedIds.clear);

  bool get _canSave =>
      !_saving && _target != null && _selectedIds.isNotEmpty && !_isOverTarget;

  /// Saves the selection as the order plan for the chosen date. If a
  /// different plan already exists for that date, asks before replacing it.
  /// In edit mode the existing plan is updated and the screen closes.
  Future<void> _savePlan() async {
    final target = _target;
    if (target == null || _selectedIds.isEmpty || _isOverTarget) return;

    setState(() => _saving = true);
    try {
      final editingId = widget.existingPlan?.id;
      final existing = await _db.getOrderPlanByDate(_selectedDate);
      if (!mounted) return;
      if (existing != null && existing.id != editingId) {
        if (!await _confirmReplace(existing)) return;
        // Editing and moved onto another plan's date: remove that plan
        // first so the UNIQUE date constraint holds.
        if (editingId != null) await _db.deleteOrderPlan(existing.id!);
      }

      final plan = OrderPlan(
        id: editingId ?? existing?.id,
        date: _selectedDate,
        targetCost: target,
        items: _selectedItems.map(OrderPlanItem.fromFoodItem).toList(),
      );
      await _db.saveOrderPlan(plan);
      if (!mounted) return;

      if (_isEditing) {
        Navigator.pop(context, true);
        return;
      }
      _showMessage(
        'Order plan saved for ${formatDisplayDate(_selectedDate)} '
        '(${formatMoney(plan.totalCost)}).',
      );
      setState(_selectedIds.clear);
    } catch (error) {
      if (mounted) _showMessage('Could not save the plan: $error', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Asks whether to overwrite the plan already saved for this date.
  Future<bool> _confirmReplace(OrderPlan existing) async {
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace existing plan?'),
        content: Text(
          'There is already a plan for ${formatDisplayDate(existing.date)} '
          'with ${existing.items.length} item(s) totalling '
          '${formatMoney(existing.totalCost)}. Replace it?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    return replace ?? false;
  }

  void _showMessage(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: isError ? AppTheme.overBudget : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _buildInputs(),
        _BudgetSummary(
          total: _total,
          target: _target,
          itemCount: _selectedIds.length,
          isOverTarget: _isOverTarget,
          onClear: _selectedIds.isEmpty ? null : _clearSelection,
        ),
        const Divider(height: 1),
        Expanded(child: _buildMenuList()),
        _buildSaveBar(),
      ],
    );
  }

  /// Bottom button that saves the current selection.
  Widget _buildSaveBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _canSave ? _savePlan : null,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_isEditing ? 'Update order plan' : 'Save order plan'),
          ),
        ),
      ),
    );
  }

  /// Target-cost field and date button.
  Widget _buildInputs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _targetController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: 'Target cost per day',
                prefixText: r'$ ',
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(formatDisplayDate(_selectedDate)),
          ),
        ],
      ),
    );
  }

  /// Menu items with checkboxes. Items that no longer fit are greyed out.
  Widget _buildMenuList() {
    final target = _target;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: _menu.length,
      itemBuilder: (context, index) {
        final item = _menu[index];
        final isSelected = _selectedIds.contains(item.id);
        final fits = target != null &&
            fitsBudget(currentTotal: _total, itemCost: item.cost, target: target);
        return CheckboxListTile(
          value: isSelected,
          onChanged: (value) => _toggleItem(item, value ?? false),
          title: Text(
            item.name,
            style: TextStyle(color: isSelected || fits ? null : Colors.grey),
          ),
          subtitle: Text(item.category),
          secondary: Text(
            formatMoney(item.cost),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          activeColor: AppTheme.osmowsRed,
        );
      },
    );
  }
}

/// Shows running total vs target, a progress bar, and a clear button.
class _BudgetSummary extends StatelessWidget {
  const _BudgetSummary({
    required this.total,
    required this.target,
    required this.itemCount,
    required this.isOverTarget,
    required this.onClear,
  });

  final double total;
  final double? target;
  final int itemCount;
  final bool isOverTarget;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final target = this.target;
    final progress = target == null ? 0.0 : (total / target).clamp(0.0, 1.0).toDouble();
    final remainingText = target == null
        ? 'Set a target to start'
        : isOverTarget
            ? 'Over target by ${formatMoney(total - target)} — remove items'
            : '${formatMoney(target - total)} left';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$itemCount item${itemCount == 1 ? '' : 's'} · '
                  '${formatMoney(total)}'
                  '${target == null ? '' : ' / ${formatMoney(target)}'}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(onPressed: onClear, child: const Text('Clear')),
            ],
          ),
          LinearProgressIndicator(
            value: progress,
            color: isOverTarget ? AppTheme.overBudget : AppTheme.osmowsRed,
            backgroundColor: AppTheme.osmowsRed.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 4),
          Text(
            remainingText,
            style: TextStyle(
              color: isOverTarget ? AppTheme.overBudget : AppTheme.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
