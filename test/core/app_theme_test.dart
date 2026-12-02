import 'dart:io';

import 'package:azkar/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme uses the bundled Cairo family, not a runtime download', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      expect(t.textTheme.bodyMedium!.fontFamily, 'Cairo');
      expect(t.textTheme.titleLarge!.fontFamily, 'Cairo');
    }
    expect(File('assets/fonts/Cairo-Variable.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/OFL-Cairo.txt').existsSync(), isTrue);
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: Cairo'));
    expect(pubspec, isNot(contains('google_fonts')));
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    expect(sources, isNot(contains('GoogleFonts')));
  });
}
