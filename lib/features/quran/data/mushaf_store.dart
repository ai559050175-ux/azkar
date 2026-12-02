import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const minFontSize = 18.0;
const maxFontSize = 44.0;
const defaultFontSize = 28.0;

class LastRead {
  const LastRead({required this.surah, required this.fraction});
  final int surah;
  final double fraction;
}

class MushafStore {
  MushafStore(this._prefs);
  final SharedPreferences _prefs;

  static const _fontKey = 'mushaf_font_size';
  static const _lastKey = 'mushaf_last_read';
  static const _bookmarksKey = 'mushaf_bookmarks';

  double readFontSize() => (_prefs.getDouble(_fontKey) ?? defaultFontSize)
      .clamp(minFontSize, maxFontSize);

  Future<void> writeFontSize(double v) =>
      _prefs.setDouble(_fontKey, v.clamp(minFontSize, maxFontSize));

  LastRead? readLastRead() {
    final raw = _prefs.getString(_lastKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final s = (j['surah'] as num).toInt();
      if (s < 1 || s > 114) return null;
      return LastRead(
        surah: s,
        fraction: ((j['fraction'] as num).toDouble()).clamp(0.0, 1.0),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> writeLastRead(LastRead l) => _prefs.setString(
    _lastKey,
    jsonEncode({'surah': l.surah, 'fraction': l.fraction.clamp(0.0, 1.0)}),
  );

  Set<String> bookmarks() =>
      (_prefs.getStringList(_bookmarksKey) ?? []).toSet();

  bool isBookmarked(int surah, int ayah) =>
      bookmarks().contains('$surah:$ayah');

  Future<void> toggleBookmark(int surah, int ayah) {
    final set = bookmarks();
    final key = '$surah:$ayah';
    if (!set.remove(key)) set.add(key);
    return _prefs.setStringList(_bookmarksKey, set.toList());
  }
}
