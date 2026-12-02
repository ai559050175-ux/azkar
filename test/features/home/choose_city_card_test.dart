import 'package:azkar/features/home/presentation/widgets/choose_city_card.dart';
import 'package:azkar/features/prayer_times/data/cities.dart';
import 'package:azkar/features/prayer_times/data/location_repository.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRepo extends LocationRepository {
  _FakeRepo(super.prefs, {required this.initial, this.afterRequest, this.pos});
  final LocationStatus initial;
  final LocationStatus? afterRequest;
  final ({double lat, double lng})? pos;

  @override
  Future<LocationStatus> status() async => initial;

  @override
  Future<LocationStatus> requestPermission() async => afterRequest ?? initial;

  @override
  Future<({double lat, double lng})?> detect() async => pos;
}

const _cairoCity = City(
  nameAr: 'القاهرة',
  countryCode: 'EG',
  lat: 30.0444,
  lng: 31.2357,
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _FakeRepo Function(SharedPreferences) make,
) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        locationRepositoryProvider.overrideWithValue(make(prefs)),
        citiesProvider.overrideWith((ref) async => const [_cairoCity]),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: const Scaffold(
          body: SingleChildScrollView(child: ChooseCityCard()),
        ),
      ),
    ),
  );
  await tester.pump();
  return ProviderScope.containerOf(tester.element(find.byType(ChooseCityCard)));
}

void main() {
  testWidgets('GPS success saves a human label, not the button text', (
    tester,
  ) async {
    final c = await _pump(
      tester,
      (p) => _FakeRepo(
        p,
        initial: LocationStatus.ready,
        pos: (lat: 30.05, lng: 31.24),
      ),
    );
    await tester.tap(find.text('استخدم موقعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    final saved = c.read(savedLocationProvider)!;
    expect(saved.label, 'موقعك الحالي');
    expect(saved.label, isNot('استخدم موقعي'));
    expect(saved.countryCode, 'EG');
    expect(saved.lat, 30.05);
  });

  testWidgets('permission denied falls back to the city list', (tester) async {
    final c = await _pump(
      tester,
      (p) => _FakeRepo(
        p,
        initial: LocationStatus.needsPermission,
        afterRequest: LocationStatus.denied,
      ),
    );
    await tester.tap(find.text('استخدم موقعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('القاهرة'), findsOneWidget);
    expect(c.read(savedLocationProvider), isNull);
    await tester.tap(find.text('القاهرة'));
    await tester.pumpAndSettle();
    expect(c.read(savedLocationProvider)!.label, 'القاهرة');
  });

  testWidgets('cancelling the explanation dialog saves nothing', (
    tester,
  ) async {
    final c = await _pump(
      tester,
      (p) => _FakeRepo(p, initial: LocationStatus.ready, pos: (lat: 1, lng: 1)),
    );
    await tester.tap(find.text('استخدم موقعي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(c.read(savedLocationProvider), isNull);
  });
}
