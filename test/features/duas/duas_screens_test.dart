import 'package:azkar/features/duas/data/duas_models.dart';
import 'package:azkar/features/duas/presentation/dua_category_screen.dart';
import 'package:azkar/features/duas/presentation/duas_categories_screen.dart';
import 'package:azkar/features/duas/presentation/duas_providers.dart';
import 'package:azkar/features/home/presentation/widgets/shortcuts_grid.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cats = [
  DuaCategory(
    id: 'quran',
    title: 'أدعية من القرآن',
    file: 'q.json',
    available: true,
  ),
  DuaCategory(
    id: 'sunnah',
    title: 'أدعية من السنة',
    file: '',
    available: false,
  ),
  DuaCategory(id: 'general', title: 'أدعية شاملة', file: '', available: false),
];
const _duas = [
  Dua(
    id: 'a',
    text: 'ربنا آتنا في الدنيا حسنة',
    source: 'سورة البقرة · الآية ٢٠١',
  ),
  Dua(id: 'b', text: 'رب اشرح لي صدري', source: 'سورة طه · الآية ٢٥'),
];

Future<void> _pump(WidgetTester tester, Widget home, {double scale = 1}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        duaCategoriesProvider.overrideWith((ref) async => _cats),
        duasProvider.overrideWith((ref, id) async {
          if (id != 'quran') throw StateError('unknown');
          return _duas;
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
  testWidgets('categories: three titles, unavailable shows soon and is inert', (
    tester,
  ) async {
    await _pump(tester, const DuasCategoriesScreen());
    expect(find.text('أدعية من القرآن'), findsOneWidget);
    expect(find.text('أدعية من السنة'), findsOneWidget);
    expect(find.text('أدعية شاملة'), findsOneWidget);
    expect(find.text('قريباً'), findsNWidgets(2));
    await tester.tap(find.text('أدعية من السنة'));
    await tester.pumpAndSettle();
    expect(find.byType(DuasCategoriesScreen), findsOneWidget);
  });

  testWidgets('category screen shows duas with sources', (tester) async {
    await _pump(tester, const DuaCategoryScreen(categoryId: 'quran'));
    expect(find.text('ربنا آتنا في الدنيا حسنة'), findsOneWidget);
    expect(find.text('سورة طه · الآية ٢٥'), findsOneWidget);
  });

  testWidgets('copy writes text and source and shows confirmation', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, const DuaCategoryScreen(categoryId: 'quran'));
    await tester.tap(find.byTooltip('نسخ').first);
    await tester.pump();
    expect(copied, 'ربنا آتنا في الدنيا حسنة\nسورة البقرة · الآية ٢٠١');
    expect(find.text('تم النسخ'), findsOneWidget);
  });

  testWidgets('unknown category shows load error', (tester) async {
    await _pump(tester, const DuaCategoryScreen(categoryId: 'nope'));
    expect(find.text('تعذّر التحميل'), findsOneWidget);
  });

  testWidgets('no overflow at 1.5x on duas screen', (tester) async {
    await _pump(
      tester,
      const DuaCategoryScreen(categoryId: 'quran'),
      scale: 1.5,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('home shortcuts include duas, no overflow at 1.5x', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(body: ShortcutsGrid()), scale: 1.5);
    expect(find.text('الأدعية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
