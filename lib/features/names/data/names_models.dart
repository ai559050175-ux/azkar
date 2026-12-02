import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

class Evidence {
  const Evidence({required this.text, this.source});
  final String text;
  final String? source;

  factory Evidence.fromJson(Map<String, dynamic> j) {
    final s = j['source'] as String?;
    return Evidence(
      text: j['text'] as String,
      source: (s == null || s.isEmpty) ? null : s,
    );
  }
}

class NameOfAllah {
  const NameOfAllah({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.meaning,
    required this.explanation,
    this.quran = const [],
    this.hadith = const [],
    this.related = const [],
  });
  final int id;
  final String name;
  final String nameArabic;
  final String meaning;
  final String explanation;
  final List<Evidence> quran;
  final List<Evidence> hadith;
  final List<String> related;

  factory NameOfAllah.fromJson(Map<String, dynamic> j) {
    List<Evidence> ev(Object? v) => ((v as List?) ?? const [])
        .map((e) => Evidence.fromJson(e as Map<String, dynamic>))
        .toList();
    return NameOfAllah(
      id: j['id'] as int,
      name: j['name'] as String,
      nameArabic: j['nameArabic'] as String,
      meaning: j['meaning'] as String,
      explanation: (j['explanation'] as String?) ?? '',
      quran: ev(j['quran']),
      hadith: ev(j['hadith']),
      related: ((j['related'] as List?) ?? const []).cast<String>(),
    );
  }
}

List<NameOfAllah> parseNames(String raw) => (jsonDecode(raw) as List)
    .map((e) => NameOfAllah.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<NameOfAllah>> loadNames(AssetBundle b) async =>
    parseNames(await b.loadString('assets/data/names_of_allah.json'));

/// Stable per-day choice: day-of-year modulo list length.
NameOfAllah nameOfDay(List<NameOfAllah> names, DateTime date) {
  if (names.isEmpty) throw ArgumentError('names must not be empty');
  final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
  return names[dayOfYear % names.length];
}
