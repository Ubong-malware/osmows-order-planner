import 'package:flutter_test/flutter_test.dart';
import 'package:osmows_order_planner/utils/budget.dart';

void main() {
  group('fitsBudget', () {
    test('allows an item that lands exactly on the target', () {
      expect(fitsBudget(currentTotal: 10.49, itemCost: 4.51, target: 15.00), isTrue);
    });

    test('rejects an item that goes one cent over', () {
      expect(fitsBudget(currentTotal: 10.49, itemCost: 4.52, target: 15.00), isFalse);
    });

    test('is not fooled by floating-point error', () {
      // 0.1 + 0.2 is 0.30000000000000004 in plain doubles.
      expect(fitsBudget(currentTotal: 0.1, itemCost: 0.2, target: 0.3), isTrue);
    });
  });

  test('sumCosts rounds to cents', () {
    expect(sumCosts([1.29, 1.29, 1.29]), 3.87);
    expect(sumCosts(const []), 0);
  });

  group('parseTargetCost', () {
    test('accepts plain and dollar-prefixed numbers', () {
      expect(parseTargetCost('25'), 25);
      expect(parseTargetCost(r' $30.5 '), 30.5);
    });

    test('rejects empty, zero, negative and invalid input', () {
      expect(parseTargetCost(''), isNull);
      expect(parseTargetCost('0'), isNull);
      expect(parseTargetCost('-5'), isNull);
      expect(parseTargetCost('abc'), isNull);
    });
  });
}
