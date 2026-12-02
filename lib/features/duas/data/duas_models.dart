import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

class Dua {
  const Dua({required this.id, required this.text, required this.source});
  final String id;
  final String text;
  final String source;

  factory Dua.fromJson(Map<String, dynamic> j) => Dua(
    id: j['id'] as String,
    text: j['text'] as String,
    source: (j['source'] as String?) ?? '',
  );
}

class DuaCategory {
  const DuaCategory({
    required this.id,
    required this.title,
    required this.file,
    required this.available,
  });
  final String id;
  final String title;
  final String file;
  final bool available;

  factory DuaCategory.fromJson(Map<String, dynamic> j) => DuaCategory(
    id: j['id'] as String,
    title: j['title'] as String,
    file: (j['file'] as String?) ?? '',
    available: (j['available'] as bool?) ?? false,
  );
}

List<Dua> parseDuaList(String raw) => (jsonDecode(raw) as List)
    .map((e) => Dua.fromJson(e as Map<String, dynamic>))
    .toList();

List<DuaCategory> parseDuaCategories(String raw) => (jsonDecode(raw) as List)
    .map((e) => DuaCategory.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<DuaCategory>> loadDuaCategories(AssetBundle b) async =>
    parseDuaCategories(await b.loadString('assets/data/duas/index.json'));

Future<List<Dua>> loadDuas(AssetBundle b, DuaCategory c) async =>
    parseDuaList(await b.loadString('assets/data/duas/${c.file}'));

String copyTextFor(Dua d) => '${d.text}\n${d.source}';
