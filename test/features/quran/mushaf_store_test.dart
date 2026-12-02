import 'package:azkar/features/quran/data/mushaf_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late MushafStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = MushafStore(prefs);
  });

  test('font size default and clamping', () async {
    expect(store.readFontSize(), 28);
    await store.writeFontSize(100);
    expect(store.readFontSize(), 44);
    await store.writeFontSize(1);
    expect(store.readFontSize(), 18);
    await store.writeFontSize(30);
    expect(store.readFontSize(), 30);
  });

  test('last read round-trips and clamps fraction', () async {
    expect(store.readLastRead(), isNull);
    await store.writeLastRead(const LastRead(surah: 2, fraction: 0.4));
    expect(store.readLastRead()!.surah, 2);
    expect(store.readLastRead()!.fraction, 0.4);
    await store.writeLastRead(const LastRead(surah: 2, fraction: 7));
    expect(store.readLastRead()!.fraction, 1);
  });

  test('corrupt or invalid last read gives null', () async {
    await prefs.setString('mushaf_last_read', '{oops');
    expect(store.readLastRead(), isNull);
    await prefs.setString('mushaf_last_read', '{"surah":500,"fraction":0.2}');
    expect(store.readLastRead(), isNull);
  });

  test('bookmarks toggle once and per surah', () async {
    await store.toggleBookmark(2, 255);
    expect(store.isBookmarked(2, 255), isTrue);
    await store.toggleBookmark(3, 255);
    expect(store.bookmarks(), {'2:255', '3:255'});
    await store.toggleBookmark(2, 255);
    expect(store.isBookmarked(2, 255), isFalse);
    expect(store.bookmarks(), {'3:255'});
  });
}
