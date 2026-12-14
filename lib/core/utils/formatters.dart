import 'package:intl/intl.dart';

// Dates are stored in SQLite as 'yyyy-MM-dd' text. That format sorts
// correctly as plain text, so "newest first" and date-range queries just work.
final DateFormat _dbDate = DateFormat('yyyy-MM-dd');

String toDbDate(DateTime date) => _dbDate.format(date);

/// Parses a stored 'yyyy-MM-dd' into a local date at midnight.
DateTime parseDbDate(String text) => _dbDate.parseStrict(text);

/// Drops the time of day.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

String formatLongDate(DateTime date) =>
    DateFormat('EEEE, d MMMM yyyy').format(date);

String formatShortDate(DateTime date) => DateFormat('d MMM').format(date);

/// 45 -> "45 min", 60 -> "1h", 95 -> "1h 35m".
String formatDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
}

/// 5.0 -> "5", 5.25 -> "5.25", 5.2 -> "5.2".
String formatNumber(double value, {int decimals = 2}) {
  final text = value.toStringAsFixed(decimals);
  if (!text.contains('.')) return text;
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

String formatDistance(double km) => '${formatNumber(km)} km';

String formatWeight(double kg) => '${formatNumber(kg, decimals: 1)} kg';
