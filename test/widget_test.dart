import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osmows_order_planner/theme/app_theme.dart';
import 'package:osmows_order_planner/widgets/brand_logo.dart';

void main() {
  testWidgets('Brand header shows the Osmow\'s name and logo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: BrandHeader())),
    );

    expect(find.text("OSMOW'S"), findsOneWidget);
    expect(find.text('Order Planner'), findsOneWidget);
    expect(find.byIcon(Icons.kebab_dining), findsOneWidget);
  });

  test('Theme uses Osmow\'s red as the primary colour', () {
    expect(AppTheme.light().colorScheme.primary, AppTheme.osmowsRed);
  });
}
