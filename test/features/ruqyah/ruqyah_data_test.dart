import 'dart:convert';
import 'dart:io';

import 'package:azkar/features/ruqyah/data/ruqyah_models.dart';
import 'package:flutter_test/flutter_test.dart';

String _f(String p) => File('assets/data/ruqyah/$p').readAsStringSync();
List<dynamic> _ayahs(int s) => jsonDecode(
  File('assets/data/quran/ayahs/${s.toString().padLeft(3, '0')}.json')
      .readAsStringSync(),
) as List<dynamic>;

int _markers(String t) => '﴿'.allMatches(t).length;

/// Strips Arabic diacritics so tests don't depend on mark ordering.
String _plain(String t) => String.fromCharCodes(
  t.runes.where(
    (r) =>
        !((r >= 0x064B && r <= 0x065F) ||
            r == 0x0670 ||
            (r >= 0x06D6 && r <= 0x06ED)),
  ),
);

void main() {
  final quran = parseRuqyahList(_f('quran_ruqyah.json'));
  final sunnah = parseRuqyahList(_f('sunnah_ruqyah.json'));

  test('quran ruqyah: 9 items with exact ayah counts', () {
    expect(quran.length, 9);
    expect(quran.map((e) => e.id).toSet().length, 9);
    expect(quran.map((e) => _markers(e.text)), [7, 1, 2, 4, 5, 6, 6, 2, 1]);
    for (final e in quran) {
      expect(e.title.trim(), isNotEmpty);
      expect(e.text.trim(), isNotEmpty);
      expect(e.source.trim(), isNotEmpty);
    }
  });

  test('quran ruqyah texts start with the exact first ayah of the range', () {
    final starts = {
      0: _ayahs(1)[0]['text'],
      1: _ayahs(2)[254]['text'],
      2: _ayahs(2)[284]['text'],
      3: _ayahs(112)[0]['text'],
      4: _ayahs(113)[0]['text'],
      5: _ayahs(114)[0]['text'],
      6: _ayahs(7)[116]['text'],
      7: _ayahs(10)[80]['text'],
      8: _ayahs(20)[68]['text'],
    };
    starts.forEach(
      (i, t) => expect(
        quran[i].text.startsWith(t as String),
        isTrue,
        reason: 'item $i',
      ),
    );
  });

  test('sunnah ruqyah: 8 verified hadith with exact sources', () {
    expect(sunnah.length, 8);
    expect(sunnah.map((e) => e.id).toSet().length, 8);
    expect(sunnah.map((e) => e.source), [
      'صحيح البخاري، حديث رقم ٥٧٤٣',
      'صحيح البخاري، حديث رقم ٥٦٧٥',
      'صحيح البخاري، حديث رقم ٥٠١٧',
      'صحيح البخاري، حديث رقم ٥٠١٦',
      'صحيح البخاري، حديث رقم ٥٧٣٦',
      'صحيح مسلم، حديث رقم ٢١٨٦',
      'صحيح مسلم، حديث رقم ٢٢٠٠',
      'صحيح مسلم، حديث رقم ٢٢٠٢',
    ]);
  });

  test('sunnah ruqyah texts contain the expected key phrases', () {
    const keys = [
      'أَذْهِبِ الْبَاسَ',
      'أَذْهِبِ الْبَاسَ',
      'قُلْ هُوَ اللَّهُ أَحَدٌ',
      'يَقْرَأُ عَلَى نَفْسِهِ بِالْمُعَوِّذَاتِ',
      'أُمِّ الْقُرْآنِ',
      'بِاسْمِ اللَّهِ أَرْقِيكَ',
      'اعْرِضُوا عَلَىَّ رُقَاكُمْ',
      'سَبْعَ مَرَّاتٍ',
    ];
    for (var i = 0; i < keys.length; i++) {
      expect(
        _plain(sunnah[i].text),
        contains(_plain(keys[i])),
        reason: 'item $i',
      );
    }
    for (final e in sunnah) {
      expect(e.text.contains('‏') || e.text.contains('‎'), isFalse);
      expect(e.title.trim(), isNotEmpty);
    }
  });

  test('index: both categories available', () {
    final c = parseRuqyahCategories(_f('index.json'));
    expect(c.map((e) => e.id), ['quran', 'sunnah']);
    expect(c.every((e) => e.available), isTrue);
  });

  test('copyTextFor = title, text, source', () {
    const e = RuqyahItem(id: 'a', title: 'ع', text: 'ن', source: 'م');
    expect(copyTextFor(e), 'ع\nن\nم');
  });
}
