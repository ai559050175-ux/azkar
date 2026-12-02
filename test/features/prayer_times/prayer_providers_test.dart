import 'dart:async';

import 'package:azkar/features/prayer_times/data/location_repository.dart';
import 'package:azkar/features/prayer_times/data/prayer_calc.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _mecca = SavedLocation(
  lat: 21.4225,
  lng: 39.8262,
  label: 'مكة',
  countryCode: 'SA',
);

Future<(ProviderContainer, StreamController<DateTime>)> _make({
  SavedLocation? saved,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  if (saved != null) await LocationRepository(prefs).save(saved);
  final clock = StreamController<DateTime>();
  final c = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      clockProvider.overrideWith((ref) => clock.stream),
    ],
  );
  addTearDown(() {
    c.dispose();
    clock.close();
  });
  return (c, clock);
}

Future<void> _tick(
  ProviderContainer c,
  StreamController<DateTime> clock,
  DateTime t,
) async {
  clock.add(t);
  await Future<void>.delayed(Duration.zero);
  c.read(clockProvider);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test('no saved location -> needs location', () async {
    final (c, clock) = await _make();
    c.listen(prayerStateProvider, (_, __) {});
    await _tick(c, clock, DateTime(2026, 12, 2, 2));
    expect(c.read(prayerStateProvider), isA<PrayerNeedsLocation>());
  });

  test('saved Mecca at 02:00 -> ready, next fajr', () async {
    final (c, clock) = await _make(saved: _mecca);
    c.listen(prayerStateProvider, (_, __) {});
    await _tick(c, clock, DateTime(2026, 12, 2, 2));
    final s = c.read(prayerStateProvider) as PrayerReady;
    expect(s.next.name, PrayerName.fajr);
  });

  test('clock past midnight changes day', () async {
    final (c, clock) = await _make(saved: _mecca);
    c.listen(prayerStateProvider, (_, __) {});
    await _tick(c, clock, DateTime(2026, 12, 2, 23, 30));
    final a = c.read(prayerStateProvider) as PrayerReady;
    await _tick(c, clock, DateTime(2026, 12, 3, 0, 5));
    final b = c.read(prayerStateProvider) as PrayerReady;
    expect(a.today.times[PrayerName.fajr]!.day, 2);
    expect(b.today.times[PrayerName.fajr]!.day, 3);
  });

  test('setting a location updates state without restart', () async {
    final (c, clock) = await _make();
    c.listen(prayerStateProvider, (_, __) {});
    await _tick(c, clock, DateTime(2026, 12, 2, 2));
    expect(c.read(prayerStateProvider), isA<PrayerNeedsLocation>());
    await c.read(savedLocationProvider.notifier).set(_mecca);
    expect(c.read(prayerStateProvider), isA<PrayerReady>());
  });
}
