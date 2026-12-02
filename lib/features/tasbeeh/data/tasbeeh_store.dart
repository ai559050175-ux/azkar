import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const defaultGoal = 33;
const minGoal = 1;
const maxGoal = 10000;

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class TasbeehStore {
  TasbeehStore(this._prefs);
  final SharedPreferences _prefs;

  int readCount(String id) {
    final v = _prefs.get('tasbeeh_count_$id');
    return v is int && v > 0 ? v : 0;
  }

  Future<void> writeCount(String id, int v) =>
      _prefs.setInt('tasbeeh_count_$id', v < 0 ? 0 : v);

  int readGoal() {
    final v = _prefs.get('tasbeeh_goal');
    return v is int ? v.clamp(minGoal, maxGoal) : defaultGoal;
  }

  Future<void> writeGoal(int v) =>
      _prefs.setInt('tasbeeh_goal', v.clamp(minGoal, maxGoal));

  String? readSelected() {
    final v = _prefs.get('tasbeeh_selected');
    return v is String ? v : null;
  }

  Future<void> writeSelected(String id) =>
      _prefs.setString('tasbeeh_selected', id);

  int readDailyTotal(DateTime today) {
    final raw = _prefs.get('tasbeeh_daily');
    if (raw is! String) return 0;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['date'] != _dateKey(today)) return 0;
      final t = (j['total'] as num).toInt();
      return t < 0 ? 0 : t;
    } catch (_) {
      return 0;
    }
  }

  Future<void> writeDailyTotal(DateTime today, int total) => _prefs.setString(
    'tasbeeh_daily',
    jsonEncode({'date': _dateKey(today), 'total': total}),
  );
}
