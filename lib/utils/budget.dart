/// Rounds to whole cents so sums like 0.1 + 0.2 compare correctly.
double roundToCents(double value) => (value * 100).roundToDouble() / 100;

/// Adds up a list of costs, rounded to cents.
double sumCosts(Iterable<double> costs) =>
    roundToCents(costs.fold(0.0, (total, cost) => total + cost));

/// True when adding [itemCost] to [currentTotal] stays at or under [target].
bool fitsBudget({
  required double currentTotal,
  required double itemCost,
  required double target,
}) {
  return roundToCents(currentTotal + itemCost) <= roundToCents(target);
}

/// Parses the target-cost text field. Returns null for empty, invalid,
/// zero or negative input.
double? parseTargetCost(String text) {
  final cleaned = text.trim().replaceAll(r'$', '');
  final value = double.tryParse(cleaned);
  if (value == null || value <= 0) return null;
  return roundToCents(value);
}
