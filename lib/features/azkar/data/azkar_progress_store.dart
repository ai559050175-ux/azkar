import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _key(String categoryId) => 'azkar_progress_$categoryId';

class AzkarProgressStore {
  AzkarProgressStore(this._prefs);
  final SharedPreferences _prefs;

  /// Remaining counts saved for [today] (local date); empty otherwise.
  Map<String, int> read(String categoryId, DateTime today) {
    final raw = _prefs.getString(_key(categoryId));
    if (raw == null) return {};
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['date'] != _dateKey(today)) return {};
      return (j['remaining'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toInt()),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> write(
    String categoryId,
    DateTime today,
    Map<String, int> remaining,
  ) => _prefs.setString(
    _key(categoryId),
    jsonEncode({'date': _dateKey(today), 'remaining': remaining}),
  );

  Future<void> clear(String categoryId) => _prefs.remove(_key(categoryId));
}
