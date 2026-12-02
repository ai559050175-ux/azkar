import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

class DailyAyah {
  const DailyAyah({
    required this.text,
    required this.surah,
    required this.ayahNumber,
  });
  final String text;
  final String surah;
  final int ayahNumber;

  factory DailyAyah.fromJson(Map<String, dynamic> j) => DailyAyah(
    text: j['text'] as String,
    surah: j['surah'] as String,
    ayahNumber: j['ayahNumber'] as int,
  );
}

List<DailyAyah> parseDailyAyahs(String raw) => (jsonDecode(raw) as List)
    .map((e) => DailyAyah.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<DailyAyah>> loadDailyAyahs(AssetBundle bundle) async =>
    parseDailyAyahs(
      await bundle.loadString('assets/data/quran/daily_ayahs.json'),
    );

/// Stable per-day choice: day-of-year modulo list length.
DailyAyah ayahForDate(List<DailyAyah> ayahs, DateTime date) {
  if (ayahs.isEmpty) throw ArgumentError('ayahs must not be empty');
  final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
  return ayahs[dayOfYear % ayahs.length];
}
