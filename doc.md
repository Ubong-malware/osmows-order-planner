# Osmow's Order Planner — Working Doc
_Last updated: 2026-12-01_

## What this is
SOFE 4640U Assignment 3: a Flutter food-ordering planner themed on Osmow's. Users set a daily
target cost, pick a date, choose menu items without going over budget, and save/query order plans.

## Stack & commands
- Stack: Flutter (Dart 3), Material 3, sqflite (local SQLite), path, intl
- `flutter pub get` · `flutter analyze` · `flutter test` · `flutter run`
- Code arrives as patches: `git apply <path-to>/NNNN-*.patch`, then commit from your own account

## File map
- `lib/main.dart` — entry point, `OsmowsApp`
- `lib/theme/app_theme.dart` — Osmow's colours + Material theme, app name
- `lib/widgets/brand_logo.dart` — logo badge + header
- `lib/screens/home_screen.dart` — bottom-nav shell (Plan / Orders / Menu)
- `lib/models/food_item.dart` — `FoodItem` + map conversion
- `lib/models/order_plan.dart` — `OrderPlan` + `OrderPlanItem` (name/cost copied at save time)
- `lib/data/database_helper.dart` — singleton SQLite helper, schema, seeding, queries, `changes` notifier
- `lib/data/seed_items.dart` — 23 seeded menu items + category list
- `lib/utils/formatters.dart` — money + date formatting, yyyy-MM-dd date keys
- `lib/utils/budget.dart` — cent rounding, `fitsBudget`, target parsing
- `lib/screens/plan_order_screen.dart` — Plan tab: target, date picker, budget-capped selection, save (asks before replacing); edit mode via `existingPlan`
- `lib/widgets/food_item_dialog.dart` — add/edit food item form (name, cost, category chips)
- `lib/screens/order_plans_screen.dart` — Orders tab: query by date (found / not found) + all plans, date DESC; edit/delete on each `OrderPlanCard`
- `lib/screens/menu_screen.dart` — Menu tab: items + costs by category; add (FAB), edit (tap), delete (bin icon)
- `test/widget_test.dart` — brand/theme tests · `test/food_item_test.dart` — model + seed tests · `test/budget_test.dart` · `test/order_plan_test.dart`

## Current status
- ✅ Done: Base project + theme; SQLite DB seeded with 23 items; Menu tab; Plan tab with budget-capped selection; save plan (DB v2); Orders tab query + list;
  food item add/update/delete; order plan update/delete — all 5 spec items covered
- 🔄 In progress: —
- ⏭️ Next: Run on emulator, take report screenshots (list in assignment §Submission 1c), write report + AI statement

## Decisions
- 2026-12-01: sqflite over Firestore — local, no account setup, seeds on first launch
- 2026-12-01: Seed inside `onCreate` — runs exactly once after install, as the spec requires
- 2026-12-01: `ValueNotifier changes` on the DB helper — screens reload after any write without a state-management package
- 2026-12-01: Budget maths rounds to cents — avoids 0.1+0.2 style float errors at the limit
- 2026-12-01: One plan per date (UNIQUE plan_date); saving onto a taken date asks to replace
- 2026-12-01: Plan items copy name + cost — old plans stay correct after menu edits/deletes
- 2026-12-01: Dates stored as yyyy-MM-dd text — `ORDER BY plan_date DESC` sorts correctly
- 2026-12-01: Editing a plan reuses PlanOrderScreen with `existingPlan` — one screen, same budget rules
- 2026-12-01: IndexedStack for tabs — keeps the plan in progress when switching tabs

## Known issues / gotchas
- Flutter is not installed in Claude's workspace: patches are checked by applying, not by `flutter test`. Run `flutter analyze` + `flutter test` locally after each patch.

## Session log (last 5 only)
- 2026-12-01: Database + seeded menu.
- 2026-12-01: Save order plans.
- 2026-12-01: Query plan by date + list of plans.
- 2026-12-01: Food item add/update/delete.
- 2026-12-01: Order plan update/delete.
