import 'dart:async';

import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/tasbeeh/presentation/tasbeeh_providers.dart';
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
  c.listen(tasbeehProvider, (_, __) {});
  clock.add(DateTime(2026, 12, 2, 9));
  await Future<void>.delayed(Duration.zero);
  c.read(clockProvider);
  await Future<void>.delayed(Duration.zero);
  return (c, clock);
}

void main() {
  test('tap increments count and daily total', () async {
    final (c, _) = await _make();
    await c.read(tasbeehProvider.notifier).tap();
    await c.read(tasbeehProvider.notifier).tap();
    final s = c.read(tasbeehProvider);
    expect(s.count, 2);
    expect(s.dailyTotal, 2);
    expect(s.goal, 33);
  });

  test(
    'reaching goal returns true; passing keeps counting, ring <= 1',
    () async {
      final (c, _) = await _make();
      final n = c.read(tasbeehProvider.notifier);
      await n.setGoal(3);
      expect(await n.tap(), isFalse);
      expect(await n.tap(), isFalse);
      expect(await n.tap(), isTrue);
      expect(c.read(tasbeehProvider).ringProgress, 1.0);
      expect(await n.tap(), isFalse);
      expect(c.read(tasbeehProvider).count, 4);
      expect(c.read(tasbeehProvider).ringProgress, closeTo(1 / 3, 1e-9));
      for (var i = 0; i < 2; i++) {
        await n.tap();
      }
      expect(c.read(tasbeehProvider).count, 6);
      expect(c.read(tasbeehProvider).ringProgress, 1.0);
    },
  );

  test('select switches to that phrase count', () async {
    final (c, _) = await _make();
    final n = c.read(tasbeehProvider.notifier);
    await n.tap();
    await n.select('t2');
    expect(c.read(tasbeehProvider).count, 0);
    await n.tap();
    await n.tap();
    await n.select('t1');
    expect(c.read(tasbeehProvider).count, 1);
    expect(c.read(tasbeehProvider).dailyTotal, 3);
  });

  test('setGoal clamps and keeps count', () async {
    final (c, _) = await _make();
    final n = c.read(tasbeehProvider.notifier);
    await n.tap();
    await n.setGoal(0);
    expect(c.read(tasbeehProvider).goal, 1);
    await n.setGoal(10001);
    expect(c.read(tasbeehProvider).goal, 10000);
    expect(c.read(tasbeehProvider).count, 1);
  });

  test('reset zeroes selected phrase only, keeps daily total', () async {
    final (c, _) = await _make();
    final n = c.read(tasbeehProvider.notifier);
    await n.tap();
    await n.select('t2');
    await n.tap();
    await n.reset();
    expect(c.read(tasbeehProvider).count, 0);
    expect(c.read(tasbeehProvider).dailyTotal, 2);
    await n.select('t1');
    expect(c.read(tasbeehProvider).count, 1);
  });

  test('next day resets daily total only', () async {
    final (c, clock) = await _make();
    await c.read(tasbeehProvider.notifier).tap();
    clock.add(DateTime(2026, 12, 3, 0, 1));
    await Future<void>.delayed(Duration.zero);
    c.read(clockProvider);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(tasbeehProvider).dailyTotal, 0);
    expect(c.read(tasbeehProvider).count, 1);
  });
}
