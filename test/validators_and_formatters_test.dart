import 'package:fitness_app/core/utils/formatters.dart';
import 'package:fitness_app/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validators', () {
    test('required text', () {
      expect(validateRequired('  ', 'Title'), 'Title is required');
      expect(validateRequired(null, 'Title'), 'Title is required');
      expect(validateRequired('Run', 'Title'), isNull);
      expect(validateRequired('x' * 61, 'Title'), contains('too long'));
    });

    test('whole numbers', () {
      expect(validateInt('', 'Duration'), 'Duration is required');
      expect(validateInt('', 'Calories', required: false), isNull);
      expect(validateInt('abc', 'Duration'), contains('whole number'));
      expect(validateInt('4.5', 'Duration'), contains('whole number'));
      expect(validateInt('0', 'Duration'), isNotNull); // min 1
      expect(validateInt('1441', 'Duration', max: 1440), isNotNull);
      expect(validateInt('45', 'Duration', max: 1440), isNull);
    });

    test('decimals accept a comma and respect the range', () {
      expect(parseDecimal('5,5'), 5.5);
      expect(parseDecimal('x'), isNull);
      expect(validateDecimal('', 'Distance'), 'Distance is required');
      expect(validateDecimal('', 'Height', required: false), isNull);
      expect(validateDecimal('5,5', 'Distance'), isNull);
      expect(validateDecimal('-1', 'Distance'), isNotNull);
      expect(validateDecimal('10', 'Weight', min: 20, max: 500), isNotNull);
      expect(validateDecimal('72.5', 'Weight', min: 20, max: 500), isNull);
    });
  });

  group('formatters', () {
    test('duration', () {
      expect(formatDuration(45), '45 min');
      expect(formatDuration(60), '1h');
      expect(formatDuration(95), '1h 35m');
    });

    test('numbers drop useless zeros', () {
      expect(formatNumber(5), '5');
      expect(formatNumber(5.2), '5.2');
      expect(formatNumber(5.25), '5.25');
      expect(formatDistance(10), '10 km');
      expect(formatWeight(72.04), '72 kg');
    });

    test('db date round trip', () {
      final date = DateTime(2026, 3, 9);
      expect(toDbDate(date), '2026-03-09');
      expect(parseDbDate('2026-03-09'), date);
      expect(dateOnly(DateTime(2026, 3, 9, 23, 59)), date);
    });
  });
}
