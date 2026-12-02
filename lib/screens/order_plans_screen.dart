import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/order_plan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Orders tab: look up the plan for one date, and browse every saved plan
/// sorted by date, newest first.
class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<OrderPlan> _plans = [];
  bool _loading = true;

  DateTime? _queryDate;
  OrderPlan? _queryResult;
  bool _queryRan = false;

  @override
  void initState() {
    super.initState();
    _db.changes.addListener(_refresh);
    _refresh();
  }

  @override
  void dispose() {
    _db.changes.removeListener(_refresh);
    super.dispose();
  }

  /// Reloads the full list and re-runs the current date query, if any.
  Future<void> _refresh() async {
    final plans = await _db.getOrderPlans();
    final queryDate = _queryDate;
    final result = queryDate == null ? null : await _db.getOrderPlanByDate(queryDate);
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _queryResult = result;
      _loading = false;
    });
  }

  /// Picks a date and looks up its order plan in the database.
  Future<void> _queryByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Find the order plan for',
    );
    if (picked == null) return;

    final date = DateUtils.dateOnly(picked);
    final result = await _db.getOrderPlanByDate(date);
    if (!mounted) return;
    setState(() {
      _queryDate = date;
      _queryResult = result;
      _queryRan = true;
    });
  }

  void _clearQuery() => setState(() {
        _queryDate = null;
        _queryResult = null;
        _queryRan = false;
      });

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _queryByDate,
                  icon: const Icon(Icons.search),
                  label: Text(
                    _queryDate == null
                        ? 'Find plan by date'
                        : formatDisplayDate(_queryDate!),
                  ),
                ),
              ),
              if (_queryRan)
                IconButton(
                  tooltip: 'Clear search',
                  onPressed: _clearQuery,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
        ),
        if (_queryRan) _buildQueryResult(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            'ALL ORDER PLANS (${_plans.length}) — NEWEST FIRST',
            style: textTheme.labelLarge?.copyWith(
              color: AppTheme.osmowsRed,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),
        if (_plans.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No order plans saved yet.')),
          )
        else
          ..._plans.map((plan) => OrderPlanCard(plan: plan)),
      ],
    );
  }

  /// Card for the searched date: the plan, or a "not found" message.
  Widget _buildQueryResult() {
    final result = _queryResult;
    if (result == null) {
      return Card(
        color: AppTheme.white,
        child: ListTile(
          leading: const Icon(Icons.event_busy, color: AppTheme.overBudget),
          title: const Text('No order plan found'),
          subtitle: Text('Nothing is saved for ${formatDisplayDate(_queryDate!)}.'),
        ),
      );
    }
    return OrderPlanCard(plan: result, initiallyExpanded: true, highlighted: true);
  }
}

/// Expandable card showing a plan's date, total vs target, and its items.
class OrderPlanCard extends StatelessWidget {
  const OrderPlanCard({
    super.key,
    required this.plan,
    this.initiallyExpanded = false,
    this.highlighted = false,
  });

  final OrderPlan plan;
  final bool initiallyExpanded;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: highlighted
          ? RoundedRectangleBorder(
              side: const BorderSide(color: AppTheme.osmowsRed, width: 2),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: ExpansionTile(
        key: PageStorageKey('plan-${plan.id}-$highlighted'),
        initiallyExpanded: initiallyExpanded,
        shape: const Border(),
        leading: const Icon(Icons.receipt_long, color: AppTheme.osmowsRed),
        title: Text(formatDisplayDate(plan.date)),
        subtitle: Text(
          '${plan.items.length} item(s) · ${formatMoney(plan.totalCost)} '
          'of ${formatMoney(plan.targetCost)} target',
        ),
        children: [
          for (final item in plan.items)
            ListTile(
              dense: true,
              title: Text(item.name),
              trailing: Text(formatMoney(item.cost)),
            ),
        ],
      ),
    );
  }
}
