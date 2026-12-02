import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

class Surah {
  const Surah({
    required this.number,
    required this.nameAr,
    required this.ayahCount,
    required this.isMakki,
  });
  final int number;
  final String nameAr;
  final int ayahCount;
  final bool isMakki;

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
    number: j['number'] as int,
    nameAr: j['nameAr'] as String,
    ayahCount: j['ayahCount'] as int,
    isMakki: j['isMakki'] as bool,
  );
}

class Ayah {
  const Ayah({required this.n, required this.text});
  final int n;
  final String text;

  factory Ayah.fromJson(Map<String, dynamic> j) =>
      Ayah(n: j['n'] as int, text: j['text'] as String);
}

List<Surah> parseSurahs(String raw) => (jsonDecode(raw) as List)
    .map((e) => Surah.fromJson(e as Map<String, dynamic>))
    .toList();

List<Ayah> parseAyahs(String raw) => (jsonDecode(raw) as List)
    .map((e) => Ayah.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<Surah>> loadSurahs(AssetBundle b) async =>
    parseSurahs(await b.loadString('assets/data/quran/surahs.json'));

Future<List<Ayah>> loadAyahs(AssetBundle b, int surah) async {
  if (surah < 1 || surah > 114) {
    throw StateError('Unknown surah: $surah');
  }
  final f = surah.toString().padLeft(3, '0');
  return parseAyahs(await b.loadString('assets/data/quran/ayahs/$f.json'));
}
