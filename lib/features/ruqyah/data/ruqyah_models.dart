import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

class RuqyahItem {
  const RuqyahItem({
    required this.id,
    required this.title,
    required this.text,
    required this.source,
  });
  final String id;
  final String title;
  final String text;
  final String source;

  factory RuqyahItem.fromJson(Map<String, dynamic> j) => RuqyahItem(
    id: j['id'] as String,
    title: j['title'] as String,
    text: j['text'] as String,
    source: (j['source'] as String?) ?? '',
  );
}

class RuqyahCategory {
  const RuqyahCategory({
    required this.id,
    required this.title,
    required this.file,
    required this.available,
  });
  final String id;
  final String title;
  final String file;
  final bool available;

  factory RuqyahCategory.fromJson(Map<String, dynamic> j) => RuqyahCategory(
    id: j['id'] as String,
    title: j['title'] as String,
    file: (j['file'] as String?) ?? '',
    available: (j['available'] as bool?) ?? false,
  );
}

List<RuqyahItem> parseRuqyahList(String raw) => (jsonDecode(raw) as List)
    .map((e) => RuqyahItem.fromJson(e as Map<String, dynamic>))
    .toList();

List<RuqyahCategory> parseRuqyahCategories(String raw) =>
    (jsonDecode(raw) as List)
        .map((e) => RuqyahCategory.fromJson(e as Map<String, dynamic>))
        .toList();

Future<List<RuqyahCategory>> loadRuqyahCategories(AssetBundle b) async =>
    parseRuqyahCategories(await b.loadString('assets/data/ruqyah/index.json'));

Future<List<RuqyahItem>> loadRuqyahItems(
  AssetBundle b,
  RuqyahCategory c,
) async => parseRuqyahList(await b.loadString('assets/data/ruqyah/${c.file}'));

String copyTextFor(RuqyahItem e) => '${e.title}\n${e.text}\n${e.source}';
