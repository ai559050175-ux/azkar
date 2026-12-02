import 'dart:async';

import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/worship/data/worship_items.dart';
import 'package:azkar/features/worship/presentation/worship_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, StreamController<DateTime>)> _make() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final clock = StreamController<DateTime>();
  final c = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      clockProvider.overrideWith((ref) => clock.stream),
    ],
  );
  addTearDown(() {
    c.dispose();
    clock.close();
  });
  c.listen(worshipProvider, (_, __) {});
  await _tick(c, clock, DateTime(2026, 12, 10, 9));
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
  test('toggle on and off persists on the selected day', () async {
    final (c, _) = await _make();
    final n = c.read(worshipProvider.notifier);
    await n.toggle('fajr');
    expect(c.read(worshipProvider).selectedDone, {'fajr'});
    expect(c.read(worshipProvider).selectedCompletion, 1 / 8);
    await n.toggle('fajr');
    expect(c.read(worshipProvider).selectedDone, isEmpty);
  });

  test('editing a past day does not change today', () async {
    final (c, _) = await _make();
    final n = c.read(worshipProvider.notifier);
    final yesterday = DateTime(2026, 12, 9);
    n.select(yesterday);
    await n.toggle('isha');
    expect(c.read(worshipProvider).selectedDone, {'isha'});
    n.select(DateTime(2026, 12, 10));
    expect(c.read(worshipProvider).selectedDone, isEmpty);
  });

  test('future day cannot be selected', () async {
    final (c, _) = await _make();
    c.read(worshipProvider.notifier).select(DateTime(2026, 12, 11));
    expect(dateOnly(c.read(worshipProvider).selected), DateTime(2026, 12, 10));
  });

  test('day change moves today and keeps the log', () async {
    final (c, clock) = await _make();
    await c.read(worshipProvider.notifier).toggle('fajr');
    await _tick(c, clock, DateTime(2026, 12, 11, 0, 5));
    final s = c.read(worshipProvider);
    expect(dateOnly(s.today), DateTime(2026, 12, 11));
    expect(dateOnly(s.selected), DateTime(2026, 12, 11));
    expect(s.selectedDone, isEmpty);
    expect(s.log[dayKey(DateTime(2026, 12, 10))], {'fajr'});
  });

  test('week has 7 days ending today', () async {
    final (c, _) = await _make();
    final w = c.read(worshipProvider).weekDays;
    expect(w.length, 7);
    expect(dateOnly(w.last), DateTime(2026, 12, 10));
    expect(dateOnly(w.first), DateTime(2026, 12, 4));
  });

  test('markAzkarDone ticks only the right item for today', () async {
    final (c, _) = await _make();
    final n = c.read(worshipProvider.notifier);
    await n.markAzkarDone('morning');
    expect(c.read(worshipProvider).selectedDone, {'azkar_morning'});
    await n.markAzkarDone('x');
    expect(c.read(worshipProvider).selectedDone, {'azkar_morning'});
    await n.markAzkarDone('evening');
    expect(c.read(worshipProvider).selectedDone, {
      'azkar_morning',
      'azkar_evening',
    });
  });

  test(
    'markAzkarDone targets today even when another day is selected',
    () async {
      final (c, _) = await _make();
      final n = c.read(worshipProvider.notifier);
      n.select(DateTime(2026, 12, 8));
      await n.markAzkarDone('morning');
      expect(c.read(worshipProvider).selectedDone, isEmpty);
      expect(c.read(worshipProvider).log[dayKey(DateTime(2026, 12, 10))], {
        'azkar_morning',
      });
    },
  );

  test('streak reflects the log', () async {
    final (c, _) = await _make();
    final n = c.read(worshipProvider.notifier);
    n.select(DateTime(2026, 12, 9));
    for (final p in prayerIds) {
      await n.toggle(p);
    }
    expect(c.read(worshipProvider).streakDays, 1);
  });
}
