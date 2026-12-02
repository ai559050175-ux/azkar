import 'dart:async';
import 'dart:io';

import 'package:azkar/features/names/data/names_models.dart';
import 'package:azkar/features/names/presentation/names_providers.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _names = parseNames(
  File('assets/data/names_of_allah.json').readAsStringSync(),
);

Future<(ProviderContainer, StreamController<DateTime>)> _make() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final clock = StreamController<DateTime>();
  final c = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      clockProvider.overrideWith((ref) => clock.stream),
      namesProvider.overrideWith((ref) async => _names),
    ],
  );
  addTearDown(() {
    c.dispose();
    clock.close();
  });
  return (c, clock);
}

Future<void> _tick(
  ProviderContainer c,
  StreamController<DateTime> clock,
  DateTime t,
) async {
  clock.add(t);
  await Future<void>.delayed(Duration.zero);
  c.read(clockProvider);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test('unknown ids error', () async {
    final (c, _) = await _make();
    for (final id in [0, 100, -1]) {
      expect(c.read(nameByIdProvider(id).future), throwsStateError);
    }
  });

  test('known id loads', () async {
    final (c, _) = await _make();
    expect((await c.read(nameByIdProvider(1).future)).id, 1);
    expect((await c.read(nameByIdProvider(99).future)).id, 99);
  });

  test('filterNames: diacritics, variants, empty and no match', () {
    final byPlain = filterNames(_names, 'رحمن');
    expect(byPlain.map((n) => n.name), contains('الرحمن'));
    final byDiacritics = filterNames(_names, 'الرَّحْمَنُ');
    expect(byDiacritics.map((n) => n.name), contains('الرحمن'));
    expect(filterNames(_names, '').length, 99);
    expect(filterNames(_names, '   ').length, 99);
    expect(filterNames(_names, 'xyz'), isEmpty);
  });

  test('name of the day changes with the clock date', () async {
    final (c, clock) = await _make();
    c.listen(nameOfDayProvider, (_, __) {});
    await c.read(namesProvider.future);
    await _tick(c, clock, DateTime(2026, 12, 2, 9));
    final a = c.read(nameOfDayProvider).value!;
    await _tick(c, clock, DateTime(2026, 12, 3, 0, 1));
    await Future<void>.delayed(Duration.zero);
    final b = c.read(nameOfDayProvider).value!;
    expect(b.id, isNot(a.id));
  });
}
