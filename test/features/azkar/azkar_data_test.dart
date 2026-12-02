import 'dart:io';

import 'package:azkar/features/azkar/data/azkar_models.dart';
import 'package:flutter_test/flutter_test.dart';

String _f(String n) => File('assets/data/azkar/$n').readAsStringSync();

void main() {
  test('morning and evening parse completely', () {
    final m = parseDhikrList(_f('morning.json'));
    final e = parseDhikrList(_f('evening.json'));
    expect(m.length, 26);
    expect(e.length, 24);
    for (final list in [m, e]) {
      expect(list.map((d) => d.id).toSet().length, list.length);
      for (final d in list) {
        expect(d.text.trim(), isNotEmpty);
        expect(d.count, greaterThanOrEqualTo(1));
      }
    }
  });

  test('index lists morning and evening', () {
    final c = parseCategories(_f('index.json'));
    expect(c.map((e) => e.id), ['morning', 'evening']);
    expect(c.first.file, 'morning.json');
  });

  test('missing optional fields use defaults', () {
    final d = Dhikr.fromJson({'id': 'x', 'text': 't', 'count': 2});
    expect(d.virtue, '');
    expect(d.source, '');
    expect(d.audio, isNull);
  });

  test('count below 1 becomes 1', () {
    expect(Dhikr.fromJson({'id': 'x', 'text': 't', 'count': 0}).count, 1);
  });
}
