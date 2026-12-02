import 'package:azkar/features/home/presentation/widgets/shortcuts_grid.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/tasbeeh/data/tasbeeh_models.dart';
import 'package:azkar/features/tasbeeh/presentation/tasbeeh_providers.dart';
import 'package:azkar/features/tasbeeh/presentation/tasbeeh_screen.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _list = [
  Tasbeeh(id: 't1', text: 'سبحان الله'),
  Tasbeeh(id: 't2', text: 'الحمد لله'),
];

Future<void> _pump(WidgetTester tester, Widget home, {double scale = 1}) async {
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
        tasbeehListProvider.overrideWith((ref) async => _list),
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
  testWidgets('shows phrase, zero count and goal', (tester) async {
    await _pump(tester, const TasbeehScreen());
    expect(find.text('سبحان الله'), findsOneWidget);
    expect(find.text('٠'), findsOneWidget);
    expect(find.text('الهدف: ٣٣'), findsOneWidget);
  });

  testWidgets('tapping anywhere counts and updates daily total', (
    tester,
  ) async {
    await _pump(tester, const TasbeehScreen());
    await tester.tapAt(const Offset(60, 600));
    await tester.pump();
    await tester.tapAt(const Offset(330, 700));
    await tester.pump();
    expect(find.text('٢'), findsOneWidget);
    expect(find.text('إجمالي اليوم: ٢'), findsOneWidget);
  });

  testWidgets('reset returns to zero', (tester) async {
    await _pump(tester, const TasbeehScreen());
    await tester.tapAt(const Offset(60, 600));
    await tester.pump();
    await tester.tap(find.byTooltip('تصفير'));
    await tester.pump();
    expect(find.text('٠'), findsOneWidget);
    expect(find.text('إجمالي اليوم: ١'), findsOneWidget);
  });

  testWidgets('goal sheet: preset works, invalid custom goals rejected', (
    tester,
  ) async {
    await _pump(tester, const TasbeehScreen());
    await tester.tap(find.text('الهدف: ٣٣'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('٩٩'));
    await tester.pumpAndSettle();
    expect(find.text('الهدف: ٩٩'), findsOneWidget);

    await tester.tap(find.text('الهدف: ٩٩'));
    await tester.pumpAndSettle();
    for (final bad in ['0', 'abc', '10001', '']) {
      await tester.enterText(find.byType(TextField), bad);
      await tester.tap(find.text('حفظ'));
      await tester.pump();
      expect(find.text('أدخل رقماً بين ١ و١٠٠٠٠'), findsOneWidget, reason: bad);
    }
    await tester.enterText(find.byType(TextField), '250');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('الهدف: ٢٥٠'), findsOneWidget);
  });

  testWidgets('phrase sheet changes the phrase', (tester) async {
    await _pump(tester, const TasbeehScreen());
    await tester.tap(find.text('سبحان الله'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الحمد لله'));
    await tester.pumpAndSettle();
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(find.text('سبحان الله'), findsNothing);
  });

  testWidgets('no overflow at 1.5x', (tester) async {
    await _pump(tester, const TasbeehScreen(), scale: 1.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home shortcuts include tasbeeh, no overflow at 1.5x', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(body: ShortcutsGrid()), scale: 1.5);
    expect(find.text('التسابيح'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
