import 'package:flutter_test/flutter_test.dart';
import 'package:sahar/arabic_format.dart';

void main() {
  test('formatArabicDate returns Arabic weekday and month with Western digits', () {
    expect(formatArabicDate(DateTime(2026, 12, 27)), 'الأحد 27 ديسمبر');
    expect(formatArabicDate(DateTime(2027, 1, 1)), 'الجمعة 1 يناير');
  });

  test('formatArabicTime uses 12-hour Arabic format with Western digits', () {
    expect(formatArabicTime(DateTime(2026, 12, 27, 0, 5)), '12:05 ص');
    expect(formatArabicTime(DateTime(2026, 12, 27, 2, 15)), '2:15 ص');
    expect(formatArabicTime(DateTime(2026, 12, 27, 12, 30)), '12:30 م');
    expect(formatArabicTime(DateTime(2026, 12, 27, 18, 4)), '6:04 م');
  });
}
