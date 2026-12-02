import 'package:azkar/features/home/presentation/widgets/shortcuts_grid.dart';
import 'package:azkar/features/ruqyah/data/ruqyah_models.dart';
import 'package:azkar/features/ruqyah/presentation/ruqyah_categories_screen.dart';
import 'package:azkar/features/ruqyah/presentation/ruqyah_category_screen.dart';
import 'package:azkar/features/ruqyah/presentation/ruqyah_providers.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cats = [
  RuqyahCategory(
    id: 'quran',
    title: 'رقية من القرآن',
    file: 'q.json',
    available: true,
  ),
  RuqyahCategory(
    id: 'sunnah',
    title: 'رقية من السنة',
    file: 's.json',
    available: true,
  ),
];

final _long = List.filled(40, 'نص طويل جداً لحديث في الرقية').join(' ');

final _items = [
  const RuqyahItem(
    id: 'a',
    title: 'الفاتحة',
    text: 'بِسْمِ اللَّهِ ﴿١﴾',
    source: 'سورة الفاتحة · الآيات ١–٧',
  ),
  RuqyahItem(
    id: 'b',
    title: 'حديث طويل',
    text: _long,
    source: 'صحيح البخاري، حديث رقم ٥٧٣٦',
  ),
];

Future<void> _pump(WidgetTester tester, Widget home, {double scale = 1}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ruqyahCategoriesProvider.overrideWith((ref) async => _cats),
        ruqyahItemsProvider.overrideWith((ref, id) async {
          if (id != 'quran' && id != 'sunnah') throw StateError('unknown');
          return _items;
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
  testWidgets('categories: both available, none says soon', (tester) async {
    await _pump(tester, const RuqyahCategoriesScreen());
    expect(find.text('رقية من القرآن'), findsOneWidget);
    expect(find.text('رقية من السنة'), findsOneWidget);
    expect(find.text('قريباً'), findsNothing);
  });

  testWidgets('category shows the medical note, titles and sources', (
    tester,
  ) async {
    await _pump(tester, const RuqyahCategoryScreen(categoryId: 'quran'));
    expect(
      find.text('الرقية الشرعية لا تغني عن مراجعة الطبيب عند المرض.'),
      findsOneWidget,
    );
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.text('سورة الفاتحة · الآيات ١–٧'), findsOneWidget);
  });

  testWidgets('copy writes title, text and source but not the note', (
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
    await _pump(tester, const RuqyahCategoryScreen(categoryId: 'quran'));
    await tester.tap(find.byTooltip('نسخ').first);
    await tester.pump();
    expect(copied, 'الفاتحة\nبِسْمِ اللَّهِ ﴿١﴾\nسورة الفاتحة · الآيات ١–٧');
    expect(copied, isNot(contains('الطبيب')));
    expect(find.text('تم النسخ'), findsOneWidget);
  });

  testWidgets('unknown category shows load error', (tester) async {
    await _pump(tester, const RuqyahCategoryScreen(categoryId: 'nope'));
    expect(find.text('تعذّر التحميل'), findsOneWidget);
  });

  testWidgets('home grid has the ruqyah shortcut; no overflow at 1.5x', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(body: ShortcutsGrid()), scale: 1.5);
    expect(find.text('الرقية الشرعية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at 1.5x on the category screen', (tester) async {
    await _pump(
      tester,
      const RuqyahCategoryScreen(categoryId: 'sunnah'),
      scale: 1.5,
    );
    expect(tester.takeException(), isNull);
  });
}
