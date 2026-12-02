import 'dart:io';

import 'package:azkar/features/names/data/names_models.dart';
import 'package:flutter_test/flutter_test.dart';

final _names = parseNames(
  File('assets/data/names_of_allah.json').readAsStringSync(),
);

void main() {
  test('exactly 99 contiguous unique names with text', () {
    expect(_names.length, 99);
    expect(_names.map((n) => n.id), List.generate(99, (i) => i + 1));
    for (final n in _names) {
      expect(n.name.trim(), isNotEmpty);
      expect(n.nameArabic.trim(), isNotEmpty);
      expect(n.meaning.trim(), isNotEmpty);
    }
  });

  test('evidence parses and a missing source becomes null', () {
    final n = NameOfAllah.fromJson({
      'id': 1,
      'name': 'ا',
      'nameArabic': 'ا',
      'meaning': 'م',
      'explanation': '',
      'quran': [
        {'text': 'آية', 'source': null},
        {'text': 'آية2', 'source': 'سورة'},
        {'text': 'آية3', 'source': ''},
      ],
      'hadith': [],
      'related': ['ب'],
    });
    expect(n.quran.map((e) => e.source), [null, 'سورة', null]);
    expect(n.hadith, isEmpty);
    expect(n.related, ['ب']);
  });

  test('nameOfDay is stable per date, changes next day, wraps', () {
    final a = nameOfDay(_names, DateTime(2026, 12, 2, 6));
    expect(nameOfDay(_names, DateTime(2026, 12, 2, 23)).id, a.id);
    expect(nameOfDay(_names, DateTime(2026, 12, 3)).id, isNot(a.id));
    final jan1 = nameOfDay(_names, DateTime(2026, 1, 1));
    // day 100 of the year has the same index as day 1 for a 99-item list.
    expect(nameOfDay(_names, DateTime(2026, 4, 10)).id, jan1.id);
  });

  test('empty list throws ArgumentError', () {
    expect(() => nameOfDay([], DateTime(2026, 1, 1)), throwsArgumentError);
  });
}
