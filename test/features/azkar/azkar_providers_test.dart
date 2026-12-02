import 'dart:async';

import 'package:azkar/features/azkar/data/azkar_models.dart';
import 'package:azkar/features/azkar/presentation/azkar_providers.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const d3 = Dhikr(id: 'a', text: 't', count: 3);
const d100 = Dhikr(id: 'b', text: 't', count: 100);
const d1 = Dhikr(id: 'c', text: 't', count: 1);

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
  c.listen(azkarProgressProvider('morning'), (_, __) {});
  c.listen(azkarProgressProvider('evening'), (_, __) {});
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
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 12, 2, 9);

  test('count-3 dhikr completes after 3 taps and stays at 0', () async {
    final (c, clock) = await _make();
    await _tick(c, clock, day);
    final n = c.read(azkarProgressProvider('morning').notifier);
    for (var i = 0; i < 3; i++) {
      await n.tap(d3);
    }
    expect(c.read(azkarProgressProvider('morning')).isDone(d3), isTrue);
    await n.tap(d3);
    expect(c.read(azkarProgressProvider('morning')).remainingFor(d3), 0);
  });

  test('count-100 dhikr needs exactly 100 taps', () async {
    final (c, clock) = await _make();
    await _tick(c, clock, day);
    final n = c.read(azkarProgressProvider('morning').notifier);
    for (var i = 0; i < 99; i++) {
      await n.tap(d100);
    }
    expect(c.read(azkarProgressProvider('morning')).isDone(d100), isFalse);
    expect(c.read(azkarProgressProvider('morning')).remainingFor(d100), 1);
    await n.tap(d100);
    expect(c.read(azkarProgressProvider('morning')).isDone(d100), isTrue);
  });

  test('reset only affects its category', () async {
    final (c, clock) = await _make();
    await _tick(c, clock, day);
    await c.read(azkarProgressProvider('morning').notifier).tap(d3);
    await c.read(azkarProgressProvider('evening').notifier).tap(d3);
    await c.read(azkarProgressProvider('morning').notifier).reset();
    expect(c.read(azkarProgressProvider('morning')).remainingFor(d3), 3);
    expect(c.read(azkarProgressProvider('evening')).remainingFor(d3), 2);
  });

  test('next day clears progress', () async {
    final (c, clock) = await _make();
    await _tick(c, clock, day);
    await c.read(azkarProgressProvider('morning').notifier).tap(d3);
    await _tick(c, clock, DateTime(2026, 12, 3, 0, 1));
    expect(c.read(azkarProgressProvider('morning')).remainingFor(d3), 3);
  });

  test('nextIncompleteIndex', () {
    const list = [d1, d3, d1];
    const p = CategoryProgress({'c': 0});
    expect(p.nextIncompleteIndex(list, after: -1), 1);
    expect(p.nextIncompleteIndex(list, after: 1), 1); // wraps to first undone
    expect(
      const CategoryProgress({'a': 0, 'c': 0})
          .nextIncompleteIndex([d3, d1], after: 0),
      isNull,
    );
    expect(
      const CategoryProgress({'c': 0}).nextIncompleteIndex([d1], after: -1),
      isNull,
    );
    expect(p.doneCount(list), 2);
  });

  test('unknown category id errors', () async {
    final (c, _) = await _make();
    expect(c.read(dhikrListProvider('nope').future), throwsStateError);
  });
}
