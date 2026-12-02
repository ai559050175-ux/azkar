import 'dart:io';

import 'package:azkar/features/duas/data/duas_models.dart';
import 'package:flutter_test/flutter_test.dart';

String _f(String n) => File('assets/data/duas/$n').readAsStringSync();

void main() {
  test('quran duas parse completely', () {
    final l = parseDuaList(_f('quran_duas.json'));
    expect(l.length, 18);
    expect(l.map((d) => d.id).toSet().length, l.length);
    for (final d in l) {
      expect(d.text.trim(), isNotEmpty);
      expect(d.source.trim(), isNotEmpty);
    }
  });

  test('index availability', () {
    final c = parseDuaCategories(_f('index.json'));
    expect(c.map((e) => e.id), ['quran', 'sunnah', 'general']);
    expect(c[0].available, isTrue);
    expect(c[1].available, isFalse);
    expect(c[2].available, isFalse);
  });
}
