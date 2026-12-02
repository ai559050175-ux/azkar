import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS Info.plist declares the location usage key exactly once', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect('NSLocationWhenInUseUsageDescription'.allMatches(plist).length, 1);
  });

  test('app is named in Arabic on Android and iOS', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="أذكار"'));
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(
      RegExp(r'<key>CFBundleDisplayName</key>\s*<string>أذكار</string>')
          .hasMatch(plist),
      isTrue,
    );
  });

  test('Surah Ibrahim is spelled the same everywhere', () {
    final surahs = jsonDecode(
      File('assets/data/quran/surahs.json').readAsStringSync(),
    ) as List;
    final name =
        surahs.firstWhere((s) => s['number'] == 14)['nameAr'] as String;
    expect(name, 'إبراهيم');
    final duas = jsonDecode(
      File('assets/data/duas/quran_duas.json').readAsStringSync(),
    ) as List;
    for (final d in duas.where(
      (d) => (d['id'] as String).startsWith('quran_014'),
    )) {
      expect(d['source'], contains('سورة $name'));
    }
  });

  test(
    'no surah name in the app starts with a bare alef where hamza belongs',
    () {
      // Guard for the one known Tanzil spelling difference.
      final raw = File('assets/data/quran/surahs.json').readAsStringSync();
      expect(raw.contains('"ابراهيم"'), isFalse);
    },
  );
}
