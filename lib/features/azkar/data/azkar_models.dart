import 'dart:convert';

class Dhikr {
  const Dhikr({
    required this.id,
    required this.text,
    required this.count,
    this.countDescription = '',
    this.virtue = '',
    this.source = '',
    this.audio,
  });

  final String id;
  final String text;
  final int count;
  final String countDescription;
  final String virtue;
  final String source;
  final String? audio;

  factory Dhikr.fromJson(Map<String, dynamic> j) {
    final c = (j['count'] as num?)?.toInt() ?? 1;
    final audio = j['audio'] as String?;
    return Dhikr(
      id: j['id'] as String,
      text: j['text'] as String,
      count: c < 1 ? 1 : c,
      countDescription: (j['countDescription'] as String?) ?? '',
      virtue: (j['virtue'] as String?) ?? '',
      source: (j['source'] as String?) ?? '',
      audio: (audio == null || audio.isEmpty) ? null : audio,
    );
  }
}

class AzkarCategory {
  const AzkarCategory({
    required this.id,
    required this.title,
    required this.file,
  });
  final String id;
  final String title;
  final String file;

  factory AzkarCategory.fromJson(Map<String, dynamic> j) => AzkarCategory(
    id: j['id'] as String,
    title: j['title'] as String,
    file: j['file'] as String,
  );
}

List<Dhikr> parseDhikrList(String raw) => (jsonDecode(raw) as List)
    .map((e) => Dhikr.fromJson(e as Map<String, dynamic>))
    .toList();

List<AzkarCategory> parseCategories(String raw) => (jsonDecode(raw) as List)
    .map((e) => AzkarCategory.fromJson(e as Map<String, dynamic>))
    .toList();
