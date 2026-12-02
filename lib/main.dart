import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Entry point: starts the Osmow's Order Planner app.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OsmowsApp());
}

/// Root widget that applies the Osmow's theme and opens the home screen.
class OsmowsApp extends StatelessWidget {
  const OsmowsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppTheme.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const HomeScreen(),
    );
  }
}
