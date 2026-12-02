import 'package:azkar/features/home/data/daily_ayah.dart';
import 'package:azkar/features/home/presentation/home_providers.dart';
import 'package:azkar/features/home/presentation/home_screen.dart';
import 'package:azkar/features/prayer_times/data/cities.dart';
import 'package:azkar/features/prayer_times/data/location_repository.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester, {
  SavedLocation? saved,
  double textScale = 1.0,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  if (saved != null) await LocationRepository(prefs).save(saved);
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWith(
          (ref) => Stream.value(DateTime(2026, 12, 2, 14, 0)),
        ),
        dailyAyahProvider.overrideWith(
          (ref) async => const DailyAyah(
            text: 'ألا بذكر الله تطمئن القلوب',
            surah: 'الرعد',
            ayahNumber: 28,
          ),
        ),
        citiesProvider.overrideWith(
          (ref) async => const [
            City(nameAr: 'القاهرة', countryCode: 'EG', lat: 30.04, lng: 31.23),
          ],
        ),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const HomeScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  const mecca = SavedLocation(
    lat: 21.4225,
    lng: 39.8262,
    label: 'مكة',
    countryCode: 'SA',
  );

  testWidgets('ready state shows hijri, next prayer, strip, ayah', (
    tester,
  ) async {
    await _pump(tester, saved: mecca);
    expect(find.textContaining('هـ'), findsOneWidget);
    expect(find.textContaining('الصلاة القادمة'), findsOneWidget);
    for (final n in ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء']) {
      expect(find.text(n), findsWidgets);
    }
    expect(find.textContaining('ألا بذكر الله'), findsOneWidget);
    expect(find.text('المصحف'), findsOneWidget);
    expect(find.text('حدّد مدينتك'), findsNothing);
  });

  testWidgets('needs-location state shows choose-city card, no countdown', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('حدّد مدينتك'), findsOneWidget);
    expect(find.textContaining('الصلاة القادمة'), findsNothing);
  });

  testWidgets('picking a city shows prayer times', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('اختر مدينة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('القاهرة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الصلاة القادمة'), findsOneWidget);
    expect(find.text('حدّد مدينتك'), findsNothing);
  });

  testWidgets('no overflow at 1.5x text scale', (tester) async {
    await _pump(tester, saved: mecca, textScale: 1.5);
    expect(tester.takeException(), isNull);
  });
}
