import 'package:azkar/features/azkar/data/azkar_models.dart';
import 'package:azkar/features/azkar/presentation/azkar_categories_screen.dart';
import 'package:azkar/features/azkar/presentation/azkar_category_screen.dart';
import 'package:azkar/features/azkar/presentation/azkar_providers.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/worship/presentation/worship_providers.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _cats = [
  AzkarCategory(id: 'morning', title: 'أذكار الصباح', file: 'morning.json'),
  AzkarCategory(id: 'evening', title: 'أذكار المساء', file: 'evening.json'),
];
const _list = [
  Dhikr(
    id: 'a',
    text: 'ذكر أول',
    count: 3,
    virtue: 'فضل أول',
    source: 'مصدر أول',
  ),
  Dhikr(id: 'b', text: 'ذكر ثان', count: 1),
  Dhikr(id: 'c', text: 'ذكر ثالث', count: 2),
];

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  double scale = 1.0,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWith(
          (ref) => Stream.value(DateTime(2026, 12, 2, 9)),
        ),
        categoriesProvider.overrideWith((ref) async => _cats),
        dhikrListProvider.overrideWith((ref, id) async {
          if (id != 'morning') throw StateError('unknown');
          return _list;
        }),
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
  testWidgets('categories screen lists morning and evening', (tester) async {
    await _pump(tester, const AzkarCategoriesScreen());
    expect(find.text('أذكار الصباح'), findsOneWidget);
    expect(find.text('أذكار المساء'), findsOneWidget);
  });

  testWidgets('category shows progress and counts down to completion', (
    tester,
  ) async {
    await _pump(tester, const AzkarCategoryScreen(categoryId: 'morning'));
    expect(find.text('٠ / ٣'), findsOneWidget);
    expect(find.text('ذكر أول'), findsOneWidget);
    await tester.tap(find.text('ذكر أول'));
    await tester.pump();
    expect(find.text('٢'), findsWidgets);
    await tester.tap(find.text('ذكر أول'));
    await tester.pump();
    await tester.tap(find.text('ذكر أول'));
    await tester.pumpAndSettle();
    expect(find.text('مكتمل'), findsOneWidget);
    expect(find.text('١ / ٣'), findsOneWidget);
    await tester.tap(find.text('ذكر أول'));
    await tester.pumpAndSettle();
    expect(find.text('١ / ٣'), findsOneWidget);
    expect(find.text('مكتمل'), findsOneWidget);
  });

  testWidgets('virtue hidden until toggled and toggling does not count', (
    tester,
  ) async {
    await _pump(tester, const AzkarCategoryScreen(categoryId: 'morning'));
    expect(find.text('فضل أول'), findsNothing);
    await tester.tap(find.text('الفضل والمصدر'));
    await tester.pump();
    expect(find.text('فضل أول'), findsOneWidget);
    expect(find.text('مصدر أول'), findsOneWidget);
    expect(find.text('٠ / ٣'), findsOneWidget);
  });

  testWidgets('restart returns progress to zero', (tester) async {
    await _pump(tester, const AzkarCategoryScreen(categoryId: 'morning'));
    await tester.tap(find.text('ذكر ثان'));
    await tester.pumpAndSettle();
    expect(find.text('١ / ٣'), findsOneWidget);
    await tester.tap(find.byTooltip('إعادة البدء'));
    await tester.pumpAndSettle();
    expect(find.text('٠ / ٣'), findsOneWidget);
  });

  testWidgets('all done does not crash', (tester) async {
    await _pump(tester, const AzkarCategoryScreen(categoryId: 'morning'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('ذكر أول'));
      await tester.pump();
    }
    await tester.tap(find.text('ذكر ثان'));
    await tester.pump();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('ذكر ثالث'));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('٣ / ٣'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown category shows load error', (tester) async {
    await _pump(tester, const AzkarCategoryScreen(categoryId: 'nope'));
    expect(find.text('تعذّر التحميل'), findsOneWidget);
  });

  testWidgets('no overflow at 1.5x', (tester) async {
    await _pump(
      tester,
      const AzkarCategoryScreen(categoryId: 'morning'),
      scale: 1.5,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('worship auto-tick fires only when the last dhikr completes', (
    tester,
  ) async {
    await _pump(tester, const AzkarCategoryScreen(categoryId: 'morning'));
    final c = ProviderScope.containerOf(
      tester.element(find.byType(AzkarCategoryScreen)),
    );
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('ذكر أول'));
      await tester.pump();
    }
    await tester.tap(find.text('ذكر ثان'));
    await tester.pump();
    expect(
      c.read(worshipProvider).log.values.expand((e) => e),
      isNot(contains('azkar_morning')),
    );
    await tester.tap(find.text('ذكر ثالث'));
    await tester.pump();
    await tester.tap(find.text('ذكر ثالث'));
    await tester.pumpAndSettle();
    expect(
      c.read(worshipProvider).log.values.expand((e) => e),
      contains('azkar_morning'),
    );
    expect(
      c.read(worshipProvider).log.values.expand((e) => e),
      isNot(contains('azkar_evening')),
    );
  });
}
