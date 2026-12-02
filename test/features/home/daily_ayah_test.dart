import 'dart:convert';
import 'dart:io';

import 'package:azkar/features/home/data/daily_ayah.dart';
import 'package:flutter_test/flutter_test.dart';

List<DailyAyah> _list(int n) => List.generate(
  n,
  (i) => DailyAyah(text: 't$i', surah: 's', ayahNumber: i + 1),
);

void main() {
  test('same date gives same ayah, consecutive days differ', () {
    final l = _list(7);
    expect(
      ayahForDate(l, DateTime(2026, 12, 2)).text,
      ayahForDate(l, DateTime(2026, 12, 2)).text,
    );
    expect(
      ayahForDate(l, DateTime(2026, 12, 2)).text,
      isNot(ayahForDate(l, DateTime(2026, 12, 3)).text),
    );
  });

  test('wraps at list length', () {
    final l = _list(7);
    final a = ayahForDate(l, DateTime(2026, 1, 1));
    final b = ayahForDate(l, DateTime(2026, 1, 8));
    expect(a.text, b.text);
  });

  test('empty list throws ArgumentError', () {
    expect(() => ayahForDate([], DateTime(2026, 1, 1)), throwsArgumentError);
  });

  test('asset JSON entries are complete', () {
    final raw = File('assets/data/quran/daily_ayahs.json').readAsStringSync();
    final list = parseDailyAyahs(raw);
    expect(list, isNotEmpty);
    for (final a in list) {
      expect(a.text.trim(), isNotEmpty);
      expect(a.surah.trim(), isNotEmpty);
      expect(a.ayahNumber, greaterThan(0));
    }
    expect(jsonDecode(raw), isA<List>());
  });
}
