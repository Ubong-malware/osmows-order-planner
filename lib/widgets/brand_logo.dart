import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Round red badge with a shawarma-style icon, used as the app's logo.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 40});

  /// Diameter of the badge in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.charcoal, width: size * 0.06),
      ),
      child: Icon(
        Icons.kebab_dining,
        color: AppTheme.osmowsRed,
        size: size * 0.6,
        semanticLabel: "Osmow's logo",
      ),
    );
  }
}

/// Large logo plus app name, shown at the top of the planning screen.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const BrandLogo(size: 72),
          const SizedBox(height: 8),
          Text(
            "OSMOW'S",
            style: textTheme.headlineSmall?.copyWith(
              color: AppTheme.osmowsRed,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          Text('Order Planner', style: textTheme.titleMedium),
        ],
      ),
    );
  }
}
