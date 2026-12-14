// Form validators. Each returns an error message, or null when the input is OK.
// They are plain functions so they can be unit-tested without any UI.

/// Parses "5.2" or "5,2" (comma decimal keyboards). Returns null if invalid.
double? parseDecimal(String? text) =>
    double.tryParse((text ?? '').trim().replaceAll(',', '.'));

String? validateRequired(String? value, String field, {int maxLength = 60}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return '$field is required';
  if (text.length > maxLength) return '$field is too long (max $maxLength)';
  return null;
}

String? validateInt(
  String? value,
  String field, {
  bool required = true,
  int min = 1,
  int max = 100000,
}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return required ? '$field is required' : null;
  final number = int.tryParse(text);
  if (number == null) return '$field must be a whole number';
  if (number < min || number > max) return '$field must be $min–$max';
  return null;
}

String? validateDecimal(
  String? value,
  String field, {
  bool required = true,
  double min = 0.01,
  double max = 100000,
}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return required ? '$field is required' : null;
  final number = parseDecimal(text);
  if (number == null) return '$field must be a number';
  if (number < min || number > max) return '$field must be $min–$max';
  return null;
}
