import 'package:azkar/features/azkar/data/azkar_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late AzkarProgressStore store;
  final day = DateTime(2026, 12, 2, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = AzkarProgressStore(prefs);
  });

  test('write then read same day round-trips', () async {
    await store.write('morning', day, {'a': 2, 'b': 0});
    expect(store.read('morning', DateTime(2026, 12, 2, 23)), {'a': 2, 'b': 0});
  });

  test('next day returns empty', () async {
    await store.write('morning', day, {'a': 2});
    expect(store.read('morning', DateTime(2026, 12, 3)), isEmpty);
  });

  test('corrupt JSON returns empty without throwing', () async {
    await prefs.setString('azkar_progress_morning', '{oops');
    expect(store.read('morning', day), isEmpty);
    await prefs.setString(
      'azkar_progress_morning',
      '{"date":"2026-12-02","remaining":5}',
    );
    expect(store.read('morning', day), isEmpty);
  });

  test('clear empties one category only', () async {
    await store.write('morning', day, {'a': 1});
    await store.write('evening', day, {'b': 1});
    await store.clear('morning');
    expect(store.read('morning', day), isEmpty);
    expect(store.read('evening', day), {'b': 1});
  });

  test('date is zero padded local date', () async {
    await store.write('morning', DateTime(2026, 1, 5), {'a': 1});
    expect(prefs.getString('azkar_progress_morning'), contains('2026-01-05'));
  });
}
