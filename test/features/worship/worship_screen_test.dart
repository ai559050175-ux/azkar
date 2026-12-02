import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/worship/data/worship_items.dart';
import 'package:azkar/features/worship/presentation/worship_providers.dart';
import 'package:azkar/features/worship/presentation/worship_screen.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 10, 9);

Future<void> _pump(WidgetTester tester, {double scale = 1}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWith((ref) => Stream.value(_now)),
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
          home: const WorshipScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

ProviderContainer _c(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(WorshipScreen)));

void main() {
  testWidgets('header shows zero progress and streak', (tester) async {
    await _pump(tester);
    expect(find.text('٠ / ٨'), findsOneWidget);
    expect(find.text('متتالية الصلوات: ٠ يوم'), findsOneWidget);
  });

  testWidgets('tapping a prayer updates the ring and persists', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('الفجر'));
    await tester.pump();
    expect(find.text('١ / ٨'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('worship_log'), contains('fajr'));
  });

  testWidgets('fasting toggles without changing the ring', (tester) async {
    await _pump(tester);
    await tester.scrollUntilVisible(
      find.text('صيام اليوم (اختياري)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('صيام اليوم (اختياري)'));
    await tester.pump();
    expect(_c(tester).read(worshipProvider).selectedCompletion, 0);
    expect(_c(tester).read(worshipProvider).selectedDone, {'fasting'});
  });

  testWidgets('past day in the strip is editable and leaves today alone', (
    tester,
  ) async {
    await _pump(tester);
    final yesterday = dayKey(DateTime(2026, 12, 9));
    await tester.tap(find.byKey(Key('day-$yesterday')));
    await tester.pump();
    await tester.tap(find.text('العشاء'));
    await tester.pump();
    expect(find.text('١ / ٨'), findsOneWidget);
    await tester.tap(find.byKey(Key('day-${dayKey(_now)}')));
    await tester.pump();
    expect(find.text('٠ / ٨'), findsOneWidget);
    final log = _c(tester).read(worshipProvider).log;
    expect(log[yesterday], {'isha'});
  });

  testWidgets('strip shows exactly 7 days', (tester) async {
    await _pump(tester);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('day-'),
      ),
      findsNWidgets(7),
    );
  });

  testWidgets('no overflow at 1.5x', (tester) async {
    await _pump(tester, scale: 1.5);
    expect(tester.takeException(), isNull);
  });
}
