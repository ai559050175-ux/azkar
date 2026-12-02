import 'dart:io';

import 'package:azkar/features/quran/data/quran_models.dart';
import 'package:flutter_test/flutter_test.dart';

String _f(String p) => File('assets/data/quran/$p').readAsStringSync();
String _n(int s) => s.toString().padLeft(3, '0');

void main() {
  final surahs = parseSurahs(_f('surahs.json'));

  test('114 surahs numbered 1..114 with 6236 ayahs in total', () {
    expect(surahs.length, 114);
    expect(surahs.map((s) => s.number), List.generate(114, (i) => i + 1));
    expect(surahs.fold<int>(0, (a, s) => a + s.ayahCount), 6236);
    expect(surahs[1].ayahCount, 286);
    expect(surahs[113].ayahCount, 6);
    expect(surahs[0].nameAr, 'الفاتحة');
    expect(surahs[0].isMakki, isTrue);
    expect(surahs[1].isMakki, isFalse);
  });

  test('every surah file matches its ayah count and numbering', () {
    for (final s in surahs) {
      final a = parseAyahs(_f('ayahs/${_n(s.number)}.json'));
      expect(a.length, s.ayahCount, reason: 'surah ${s.number}');
      expect(a.map((e) => e.n), List.generate(s.ayahCount, (i) => i + 1));
      for (final e in a) {
        expect(e.text.trim(), isNotEmpty);
      }
    }
  });

  test('no surah except the first starts with the bismillah', () {
    for (var n = 2; n <= 114; n++) {
      final first = parseAyahs(_f('ayahs/${_n(n)}.json')).first.text;
      expect(
        first.contains('ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
        isFalse,
        reason: 'surah $n',
      );
      expect(first.trim(), isNotEmpty);
    }
    expect(
      parseAyahs(_f('ayahs/002.json')).first.text.startsWith('الٓمٓ'),
      isTrue,
    );
  });
}
