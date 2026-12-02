# Osmow's Order Planner — Working Doc
_Last updated: 2026-12-01_

## What this is
SOFE 4640U Assignment 3: a Flutter food-ordering planner themed on Osmow's. Users set a daily
target cost, pick a date, choose menu items without going over budget, and save/query order plans.

## Stack & commands
- Stack: Flutter (Dart 3), Material 3, sqflite (local SQLite), intl
- `flutter pub get` · `flutter analyze` · `flutter test` · `flutter run`
- Code arrives as patches: `git apply <path-to>/NNNN-*.patch`, then commit from your own account

## File map
- `lib/main.dart` — entry point, `OsmowsApp`
- `lib/theme/app_theme.dart` — Osmow's colours + Material theme, app name
- `lib/widgets/brand_logo.dart` — logo badge + header
- `lib/screens/home_screen.dart` — bottom-nav shell (Plan / Orders / Menu)
- `test/widget_test.dart` — brand/theme tests

## Current status
- ✅ Done: Base project, app name, theme, logo, navigation shell
- 🔄 In progress: —
- ⏭️ Next: SQLite database with 20+ seeded menu items + Menu tab listing items and costs

## Decisions
- 2026-12-01: sqflite over Firestore — local, no account setup, seeds on first launch
- 2026-12-01: IndexedStack for tabs — keeps the plan in progress when switching tabs

## Known issues / gotchas
- Flutter is not installed in Claude's workspace: patches are checked by applying, not by `flutter test`. Run `flutter analyze` + `flutter test` locally after each patch.

## Session log (last 5 only)
- 2026-12-01: Base project + Osmow's theme.
