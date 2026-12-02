import 'package:azkar/features/home/data/hijri_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatHijri has suffix and no ASCII digits', () {
    final s = formatHijri(DateTime(2026, 12, 2));
    expect(s, contains('هـ'));
    expect(RegExp(r'[0-9]').hasMatch(s), isFalse);
  });

  test('adjustDays shifts by one day', () {
    final a = formatHijri(DateTime(2026, 12, 2), adjustDays: 1);
    final b = formatHijri(DateTime(2026, 12, 3));
    expect(a, b);
  });

  test('toArabicDigits converts', () {
    expect(toArabicDigits('0123456789'), '٠١٢٣٤٥٦٧٨٩');
  });
}
