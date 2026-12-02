import 'dart:io';

import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/quran/data/mushaf_store.dart';
import 'package:azkar/features/quran/data/quran_models.dart';
import 'package:azkar/features/quran/presentation/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _make() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final all = parseSurahs(
    File('assets/data/quran/surahs.json').readAsStringSync(),
  );

  test('unknown surah number errors', () async {
    final c = await _make();
    expect(c.read(ayahsProvider(0).future), throwsStateError);
    expect(c.read(ayahsProvider(115).future), throwsStateError);
  });

  test('ayahs load for surah 1', () async {
    final c = await _make();
    expect((await c.read(ayahsProvider(1).future)).length, 7);
  });

  test('font size updates, persists and clamps', () async {
    final c = await _make();
    expect(c.read(fontSizeProvider), 28);
    await c.read(fontSizeProvider.notifier).set(36);
    expect(c.read(fontSizeProvider), 36);
    await c.read(fontSizeProvider.notifier).set(999);
    expect(c.read(fontSizeProvider), maxFontSize);
    expect(
      MushafStore(c.read(sharedPrefsProvider)).readFontSize(),
      maxFontSize,
    );
  });

  test('bookmark toggle', () async {
    final c = await _make();
    await c.read(bookmarksProvider.notifier).toggle(2, 255);
    expect(c.read(bookmarksProvider), {'2:255'});
    await c.read(bookmarksProvider.notifier).toggle(2, 255);
    expect(c.read(bookmarksProvider), isEmpty);
  });

  test('last read set', () async {
    final c = await _make();
    expect(c.read(lastReadProvider), isNull);
    await c
        .read(lastReadProvider.notifier)
        .set(const LastRead(surah: 18, fraction: .5));
    expect(c.read(lastReadProvider)!.surah, 18);
  });

  test('filterSurahs ignores diacritics and letter variants', () {
    expect(filterSurahs(all, 'بقره').map((s) => s.number), contains(2));
    expect(filterSurahs(all, 'البقرة').map((s) => s.number), contains(2));
    expect(filterSurahs(all, 'ال عمران').map((s) => s.number), contains(3));
    expect(filterSurahs(all, '').length, 114);
    expect(filterSurahs(all, 'xyz'), isEmpty);
  });
}
