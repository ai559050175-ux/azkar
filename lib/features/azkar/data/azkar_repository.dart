import 'package:flutter/services.dart' show AssetBundle;

import 'azkar_models.dart';

Future<List<AzkarCategory>> loadCategories(AssetBundle b) async =>
    parseCategories(await b.loadString('assets/data/azkar/index.json'));

Future<List<Dhikr>> loadDhikr(AssetBundle b, AzkarCategory c) async =>
    parseDhikrList(await b.loadString('assets/data/azkar/${c.file}'));
