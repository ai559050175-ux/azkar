import 'package:azkar/features/worship/data/worship_items.dart';
import 'package:azkar/features/worship/data/worship_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Set<String> _prayers() => {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};

void main() {
  late SharedPreferences prefs;
  late WorshipStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = WorshipStore(prefs);
  });

  test('completionOf counts the 8 core items only', () {
    expect(completionOf({}), 0);
    expect(completionOf(_prayers()), 5 / 8);
    expect(
      completionOf({..._prayers(), 'azkar_morning', 'azkar_evening', 'quran'}),
      1.0,
    );
    expect(completionOf({'fasting'}), 0);
    expect(
      completionOf({
        ..._prayers(),
        'fasting',
        'azkar_morning',
        'azkar_evening',
        'quran',
      }),
      1.0,
    );
  });

  test('streak rules', () {
    final today = DateTime(2026, 12, 10, 9);
    String k(int daysAgo) => dayKey(today.subtract(Duration(days: daysAgo)));
    expect(streak({}, today), 0);
    // today incomplete, yesterday + before complete -> 2
    expect(streak({k(1): _prayers(), k(2): _prayers()}, today), 2);
    // today complete extends
    expect(streak({k(0): _prayers(), k(1): _prayers()}, today), 2);
    // a gap breaks it
    expect(streak({k(1): _prayers(), k(3): _prayers()}, today), 1);
    // fasting-only day does not count
    expect(
      streak({
        k(1): {'fasting'},
      }, today),
      0,
    );
    // four prayers is not enough
    expect(
      streak({
        k(1): {'fajr', 'dhuhr', 'asr', 'maghrib'},
      }, today),
      0,
    );
  });

  test('dayKey is zero padded', () {
    expect(dayKey(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
  });

  test('setDone round-trips and unsets', () async {
    final d = DateTime(2026, 12, 2);
    await store.setDone(d, 'fajr', true);
    await store.setDone(d, 'quran', true);
    expect(store.readDay(d), {'fajr', 'quran'});
    await store.setDone(d, 'fajr', false);
    expect(store.readDay(d), {'quran'});
    expect(store.readDay(DateTime(2026, 12, 3)), isEmpty);
  });

  test('unknown ids are ignored', () async {
    final d = DateTime(2026, 12, 2);
    await store.setDone(d, 'bogus', true);
    expect(store.readDay(d), isEmpty);
  });

  test('corrupt log reads as empty', () async {
    await prefs.setString('worship_log', '{oops');
    expect(store.readLog(), isEmpty);
    await prefs.setString('worship_log', '{"2026-12-02":"fajr"}');
    expect(store.readLog(), isEmpty);
  });

  test('log is pruned to the newest 400 days', () async {
    final base = DateTime(2025, 1, 1);
    for (var i = 0; i < 405; i++) {
      await store.setDone(base.add(Duration(days: i)), 'fajr', true);
    }
    final log = store.readLog();
    expect(log.length, 400);
    expect(log.containsKey(dayKey(base)), isFalse);
    expect(
      log.containsKey(dayKey(base.add(const Duration(days: 404)))),
      isTrue,
    );
  });
}
