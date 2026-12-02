import 'package:intl/intl.dart';

final NumberFormat _money = NumberFormat.currency(locale: 'en_CA', symbol: r'$');
final DateFormat _displayDate = DateFormat('EEE, MMM d, yyyy');
final DateFormat _dateKey = DateFormat('yyyy-MM-dd');

/// Formats a dollar amount, e.g. 15.5 → "$15.50".
String formatMoney(double amount) => _money.format(amount);

/// Formats a date for display, e.g. "Tue, Dec 1, 2026".
String formatDisplayDate(DateTime date) => _displayDate.format(date);

/// Formats a date as the yyyy-MM-dd key stored in the database.
/// This format sorts correctly as text, so ORDER BY works on it.
String toDateKey(DateTime date) => _dateKey.format(date);

/// Parses a yyyy-MM-dd database key back into a date.
DateTime fromDateKey(String key) => _dateKey.parse(key);
