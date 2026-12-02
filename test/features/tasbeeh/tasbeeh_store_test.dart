import 'dart:io';

import 'package:azkar/features/tasbeeh/data/tasbeeh_models.dart';
import 'package:azkar/features/tasbeeh/data/tasbeeh_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late TasbeehStore store;
  final day = DateTime(2026, 12, 2, 9);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = TasbeehStore(prefs);
  });

  test('asset has 8 unique non-empty phrases', () {
    final l = parseTasbeehList(
      File('assets/data/tasbeeh.json').readAsStringSync(),
    );
    expect(l.length, 8);
    expect(l.map((e) => e.id).toSet().length, 8);
    for (final t in l) {
      expect(t.text.trim(), isNotEmpty);
    }
  });

  test('defaults', () {
    expect(store.readGoal(), 33);
    expect(store.readSelected(), isNull);
    expect(store.readCount('t1'), 0);
    expect(store.readDailyTotal(day), 0);
  });

  test('goal clamps to 1..10000', () async {
    await store.writeGoal(0);
    expect(store.readGoal(), 1);
    await store.writeGoal(99999);
    expect(store.readGoal(), 10000);
    await store.writeGoal(99);
    expect(store.readGoal(), 99);
  });

  test('counts are per phrase and never negative', () async {
    await store.writeCount('t1', 5);
    await store.writeCount('t2', 7);
    await store.writeCount('t3', -4);
    expect(store.readCount('t1'), 5);
    expect(store.readCount('t2'), 7);
    expect(store.readCount('t3'), 0);
  });

  test('daily total round-trips and resets next day', () async {
    await store.writeDailyTotal(day, 12);
    expect(store.readDailyTotal(DateTime(2026, 12, 2, 23)), 12);
    expect(store.readDailyTotal(DateTime(2026, 12, 3)), 0);
  });

  test('corrupt prefs fall back to defaults', () async {
    await prefs.setString('tasbeeh_daily', '{oops');
    expect(store.readDailyTotal(day), 0);
    await prefs.setString('tasbeeh_goal', 'abc');
    expect(store.readGoal(), 33);
  });
}
