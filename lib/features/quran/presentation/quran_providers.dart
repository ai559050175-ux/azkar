import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../data/mushaf_store.dart';
import '../data/quran_models.dart';

final mushafStoreProvider = Provider<MushafStore>(
  (ref) => MushafStore(ref.watch(sharedPrefsProvider)),
);

final surahsProvider = FutureProvider<List<Surah>>(
  (ref) => loadSurahs(rootBundle),
);

final ayahsProvider = FutureProvider.family<List<Ayah>, int>(
  (ref, surah) => loadAyahs(rootBundle, surah),
);

class FontSizeNotifier extends Notifier<double> {
  @override
  double build() => ref.watch(mushafStoreProvider).readFontSize();

  Future<void> set(double v) async {
    state = v.clamp(minFontSize, maxFontSize);
    await ref.read(mushafStoreProvider).writeFontSize(state);
  }
}

final fontSizeProvider = NotifierProvider<FontSizeNotifier, double>(
  FontSizeNotifier.new,
);

class LastReadNotifier extends Notifier<LastRead?> {
  @override
  LastRead? build() => ref.watch(mushafStoreProvider).readLastRead();

  Future<void> set(LastRead l) async {
    state = l;
    await ref.read(mushafStoreProvider).writeLastRead(l);
  }
}

final lastReadProvider = NotifierProvider<LastReadNotifier, LastRead?>(
  LastReadNotifier.new,
);

class BookmarksNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(mushafStoreProvider).bookmarks();

  Future<void> toggle(int surah, int ayah) async {
    await ref.read(mushafStoreProvider).toggleBookmark(surah, ayah);
    state = ref.read(mushafStoreProvider).bookmarks();
  }
}

final bookmarksProvider = NotifierProvider<BookmarksNotifier, Set<String>>(
  BookmarksNotifier.new,
);

/// Lowercase-equivalent for Arabic search: strips diacritics/tatweel and
/// unifies alef, ta marbuta and ya forms.
String normalizeArabic(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if ((r >= 0x064B && r <= 0x065F) ||
        r == 0x0670 ||
        r == 0x0640 ||
        (r >= 0x06D6 && r <= 0x06ED)) {
      continue;
    }
    switch (r) {
      case 0x0623 || 0x0625 || 0x0622 || 0x0671:
        b.writeCharCode(0x0627);
      case 0x0629:
        b.writeCharCode(0x0647);
      case 0x0649:
        b.writeCharCode(0x064A);
      default:
        b.writeCharCode(r);
    }
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

List<Surah> filterSurahs(List<Surah> all, String query) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return all;
  return all.where((s) => normalizeArabic(s.nameAr).contains(q)).toList();
}
