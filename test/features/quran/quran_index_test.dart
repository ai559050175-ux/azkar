import 'dart:io';

import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/quran/data/quran_models.dart';
import 'package:azkar/features/quran/presentation/bookmarks_screen.dart';
import 'package:azkar/features/quran/presentation/quran_index_screen.dart';
import 'package:azkar/features/quran/presentation/quran_providers.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Map<String, Object> prefsValues = const {},
  double scale = 1,
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  final surahs = parseSurahs(
    File('assets/data/quran/surahs.json').readAsStringSync(),
  );
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        surahsProvider.overrideWith((ref) async => surahs),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: home,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('index lists surahs with details', (tester) async {
    await _pump(tester, const QuranIndexScreen());
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.textContaining('مكية'), findsWidgets);
    expect(find.text('متابعة القراءة'), findsNothing);
  });

  testWidgets('search filters the list', (tester) async {
    await _pump(tester, const QuranIndexScreen());
    await tester.enterText(find.byType(TextField), 'بقره');
    await tester.pump();
    expect(find.text('البقرة'), findsOneWidget);
    expect(find.text('الفاتحة'), findsNothing);
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  testWidgets('continue card appears when a last read exists', (tester) async {
    await _pump(
      tester,
      const QuranIndexScreen(),
      prefsValues: {'mushaf_last_read': '{"surah":2,"fraction":0.3}'},
    );
    expect(find.text('متابعة القراءة'), findsOneWidget);
    expect(find.textContaining('البقرة'), findsWidgets);
  });

  testWidgets('bookmarks screen lists items and shows empty state', (
    tester,
  ) async {
    await _pump(tester, const BookmarksScreen());
    expect(find.text('لا توجد علامات مرجعية بعد'), findsOneWidget);
    await _pump(
      tester,
      const BookmarksScreen(),
      prefsValues: {
        'mushaf_bookmarks': ['2:255', '1:2'],
      },
    );
    expect(find.text('سورة البقرة · الآية ٢٥٥'), findsOneWidget);
    expect(find.text('سورة الفاتحة · الآية ٢'), findsOneWidget);
  });

  testWidgets('index has no overflow at 1.5x', (tester) async {
    await _pump(tester, const QuranIndexScreen(), scale: 1.5);
    expect(tester.takeException(), isNull);
  });
}
