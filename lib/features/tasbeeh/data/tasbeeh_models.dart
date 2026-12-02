import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

class Tasbeeh {
  const Tasbeeh({required this.id, required this.text});
  final String id;
  final String text;

  factory Tasbeeh.fromJson(Map<String, dynamic> j) =>
      Tasbeeh(id: j['id'] as String, text: j['text'] as String);
}

List<Tasbeeh> parseTasbeehList(String raw) => (jsonDecode(raw) as List)
    .map((e) => Tasbeeh.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<Tasbeeh>> loadTasbeeh(AssetBundle b) async =>
    parseTasbeehList(await b.loadString('assets/data/tasbeeh.json'));
