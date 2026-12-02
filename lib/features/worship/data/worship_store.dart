import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'worship_items.dart';

const _key = 'worship_log';
const _maxDays = 400;

class WorshipStore {
  WorshipStore(this._prefs);
  final SharedPreferences _prefs;

  Map<String, Set<String>> readLog() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return j.map(
        (k, v) => MapEntry(k, (v as List).map((e) => e as String).toSet()),
      );
    } catch (_) {
      return {};
    }
  }

  Set<String> readDay(DateTime day) => readLog()[dayKey(day)] ?? {};

  Future<void> setDone(DateTime day, String id, bool done) {
    if (!allItems.contains(id)) return Future.value();
    final log = readLog();
    final s = {...(log[dayKey(day)] ?? <String>{})};
    done ? s.add(id) : s.remove(id);
    if (s.isEmpty) {
      log.remove(dayKey(day));
    } else {
      log[dayKey(day)] = s;
    }
    if (log.length > _maxDays) {
      final keys = log.keys.toList()..sort();
      for (final k in keys.take(log.length - _maxDays)) {
        log.remove(k);
      }
    }
    return _prefs.setString(
      _key,
      jsonEncode(log.map((k, v) => MapEntry(k, v.toList()))),
    );
  }
}
