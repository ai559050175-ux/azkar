import 'package:azkar/features/home/presentation/widgets/name_of_day_card.dart';
import 'package:azkar/features/home/presentation/widgets/shortcuts_grid.dart';
import 'package:azkar/features/names/data/names_models.dart';
import 'package:azkar/features/names/presentation/name_detail_screen.dart';
import 'package:azkar/features/names/presentation/names_index_screen.dart';
import 'package:azkar/features/names/presentation/names_providers.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _long = List.filled(
  60,
  'شرح طويل جداً لاسم من أسماء الله الحسنى',
).join(' ');

final _names = [
  for (var i = 1; i <= 99; i++)
    NameOfAllah(
      id: i,
      name: i == 1 ? 'الرحمن' : 'اسم$i',
      nameArabic: i == 1 ? 'الرَّحْمَنُ' : 'اسم$i',
      meaning: 'معنى $i',
      explanation: i == 1 ? _long : '',
      quran: i == 1
          ? const [
              Evidence(text: 'آية بمصدر', source: 'سورة الفاتحة، الآية: ١.'),
              Evidence(text: 'آية بلا مصدر'),
            ]
          : const [],
      hadith: const [],
    ),
];

Future<void> _pump(WidgetTester tester, Widget home, {double scale = 1}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        namesProvider.overrideWith((ref) async => _names),
        nameOfDayProvider.overrideWith((ref) async => _names[1]),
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
  testWidgets('index lists names; search filters; no match message', (
    tester,
  ) async {
    await _pump(tester, const NamesIndexScreen());
    expect(find.text('الرَّحْمَنُ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'رحمن');
    await tester.pump();
    expect(find.text('الرَّحْمَنُ'), findsOneWidget);
    expect(find.text('اسم2'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  testWidgets('detail: meaning, sections, null source shows no source line', (
    tester,
  ) async {
    await _pump(tester, const NameDetailScreen(id: 1));
    expect(find.text('معنى 1'), findsOneWidget);
    expect(find.text('الآيات'), findsOneWidget);
    expect(find.text('الأحاديث'), findsNothing);
    await tester.tap(find.text('الآيات'));
    await tester.pumpAndSettle();
    expect(find.text('آية بمصدر'), findsOneWidget);
    expect(find.text('سورة الفاتحة، الآية: ١.'), findsOneWidget);
    expect(find.text('آية بلا مصدر'), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('prev disabled on 1, next disabled on 99', (tester) async {
    await _pump(tester, const NameDetailScreen(id: 1));
    TextButton b(String t) =>
        tester.widget<TextButton>(find.widgetWithText(TextButton, t));
    expect(b('السابق').onPressed, isNull);
    expect(b('التالي').onPressed, isNotNull);
    await _pump(tester, const NameDetailScreen(id: 99));
    expect(b('التالي').onPressed, isNull);
    expect(b('السابق').onPressed, isNotNull);
  });

  testWidgets('copy writes name and meaning', (tester) async {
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
    await _pump(tester, const NameDetailScreen(id: 1));
    await tester.tap(find.byTooltip('نسخ'));
    await tester.pump();
    expect(copied, 'الرَّحْمَنُ\nمعنى 1');
  });

  testWidgets('unknown id shows load error', (tester) async {
    await _pump(tester, const NameDetailScreen(id: 0));
    expect(find.text('تعذّر التحميل'), findsOneWidget);
  });

  testWidgets('home card shows name of the day and meaning', (tester) async {
    await _pump(tester, const Scaffold(body: NameOfDayCard()));
    expect(find.text('اسم اليوم'), findsOneWidget);
    expect(find.text('اسم2'), findsOneWidget);
    expect(find.text('معنى 2'), findsOneWidget);
  });

  testWidgets('home grid has names shortcut; no overflow at 1.5x', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(body: ShortcutsGrid()), scale: 1.5);
    expect(find.text('أسماء الله الحسنى'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at 1.5x on index, detail and card', (tester) async {
    await _pump(tester, const NamesIndexScreen(), scale: 1.5);
    expect(tester.takeException(), isNull);
    await _pump(tester, const NameDetailScreen(id: 1), scale: 1.5);
    await tester.tap(find.text('الشرح'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _pump(tester, const Scaffold(body: NameOfDayCard()), scale: 1.5);
    expect(tester.takeException(), isNull);
  });
}
