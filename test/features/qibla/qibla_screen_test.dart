import 'dart:async';

import 'package:azkar/features/prayer_times/data/location_repository.dart';
import 'package:azkar/features/prayer_times/data/cities.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/qibla/data/qibla_math.dart';
import 'package:azkar/features/qibla/presentation/qibla_providers.dart';
import 'package:azkar/features/qibla/presentation/qibla_screen.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _cairo = SavedLocation(
  lat: 30.0444,
  lng: 31.2357,
  label: 'القاهرة',
  countryCode: 'EG',
);
final _bearing = qiblaBearing(30.0444, 31.2357);

Future<StreamController<CompassReading?>> _pump(
  WidgetTester tester, {
  SavedLocation? saved,
  double scale = 1,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  if (saved != null) await LocationRepository(prefs).save(saved);
  final ctl = StreamController<CompassReading?>();
  addTearDown(() {
    ctl.close();
  });
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        compassEventsProvider.overrideWith((ref) => ctl.stream),
        citiesProvider.overrideWith((ref) async => const <City>[]),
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
          home: const QiblaScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  return ctl;
}

Future<void> _send(
  WidgetTester t,
  StreamController<CompassReading?> c,
  CompassReading? r,
) async {
  c.add(r);
  await t.pump();
  await t.pump();
}

void main() {
  testWidgets('needs location shows the choose-city card', (tester) async {
    await _pump(tester);
    expect(find.text('حدّد مدينتك'), findsOneWidget);
    expect(find.byKey(const Key('qibla-arrow')), findsNothing);
  });

  testWidgets('no sensor shows text fallback with angle and distance', (
    tester,
  ) async {
    final c = await _pump(tester, saved: _cairo);
    await _send(tester, c, null);
    expect(find.text('البوصلة غير متاحة على هذا الجهاز'), findsOneWidget);
    expect(find.textContaining('جنوب شرق'), findsOneWidget);
    expect(find.textContaining('المسافة إلى مكة'), findsOneWidget);
    expect(find.textContaining('كم'), findsOneWidget);
  });

  testWidgets('live shows arrow; aligned shows the facing message', (
    tester,
  ) async {
    final c = await _pump(tester, saved: _cairo);
    await _send(tester, c, const CompassReading(heading: 0));
    expect(find.byKey(const Key('qibla-arrow')), findsOneWidget);
    expect(find.text('القبلة أمامك'), findsNothing);
    // Sensors report many times a second; smoothing converges over a few.
    for (var i = 0; i < 25; i++) {
      await _send(tester, c, CompassReading(heading: _bearing));
    }
    expect(find.text('القبلة أمامك'), findsOneWidget);
  });

  testWidgets('user in Mecca sees a message instead of a meaningless angle', (
    tester,
  ) async {
    final c = await _pump(
      tester,
      saved: const SavedLocation(
        lat: 21.4225,
        lng: 39.8262,
        label: 'مكة',
        countryCode: 'SA',
      ),
    );
    await _send(tester, c, null);
    expect(find.text('أنت في مكة المكرمة'), findsOneWidget);
    expect(find.textContaining('زاوية القبلة'), findsNothing);
  });

  testWidgets('dial shows full direction words', (tester) async {
    final c = await _pump(tester, saved: _cairo);
    await _send(tester, c, const CompassReading(heading: 0));
    for (final w in ['شمال', 'شرق', 'جنوب', 'غرب']) {
      expect(find.text(w), findsWidgets, reason: w);
    }
  });

  testWidgets('poor accuracy shows calibration hint', (tester) async {
    final c = await _pump(tester, saved: _cairo);
    await _send(tester, c, const CompassReading(heading: 10, accuracy: 40));
    expect(find.text('حرّك الهاتف على شكل ٨ لمعايرة البوصلة'), findsOneWidget);
    await _send(tester, c, const CompassReading(heading: 10, accuracy: 5));
    expect(find.text('حرّك الهاتف على شكل ٨ لمعايرة البوصلة'), findsNothing);
  });

  testWidgets('no overflow at 1.5x', (tester) async {
    final c = await _pump(tester, saved: _cairo, scale: 1.5);
    await _send(tester, c, const CompassReading(heading: 10, accuracy: 40));
    expect(tester.takeException(), isNull);
  });
}
