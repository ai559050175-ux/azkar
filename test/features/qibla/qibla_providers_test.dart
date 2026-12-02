import 'dart:async';

import 'package:azkar/features/prayer_times/data/location_repository.dart';
import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/qibla/data/qibla_math.dart';
import 'package:azkar/features/qibla/presentation/qibla_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _cairo = SavedLocation(
  lat: 30.0444,
  lng: 31.2357,
  label: 'القاهرة',
  countryCode: 'EG',
);
final _bearing = qiblaBearing(30.0444, 31.2357);

Future<(ProviderContainer, StreamController<CompassReading?>)> _make({
  SavedLocation? saved,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  if (saved != null) await LocationRepository(prefs).save(saved);
  final ctl = StreamController<CompassReading?>();
  final c = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      compassEventsProvider.overrideWith((ref) => ctl.stream),
    ],
  );
  addTearDown(() {
    c.dispose();
    ctl.close();
  });
  c.listen(qiblaStateProvider, (_, __) {});
  return (c, ctl);
}

Future<void> _send(
  StreamController<CompassReading?> ctl,
  CompassReading? r,
) async {
  ctl.add(r);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test('no location -> needs location', () async {
    final (c, _) = await _make();
    expect(c.read(qiblaStateProvider), isA<QiblaNeedsLocation>());
  });

  test('location before any sensor event -> loading', () async {
    final (c, _) = await _make(saved: _cairo);
    expect(c.read(qiblaStateProvider), isA<QiblaLoading>());
  });

  test('null event -> static with bearing, label and distance', () async {
    final (c, ctl) = await _make(saved: _cairo);
    await _send(ctl, null);
    final s = c.read(qiblaStateProvider) as QiblaStatic;
    expect(s.bearing, closeTo(136, 1));
    expect(s.label, 'جنوب شرق');
    expect(s.distanceKm, closeTo(1280, 30));
  });

  test('heading 90 -> live with matching delta', () async {
    final (c, ctl) = await _make(saved: _cairo);
    await _send(ctl, const CompassReading(heading: 90));
    final s = c.read(qiblaStateProvider) as QiblaLive;
    expect(s.delta, closeTo(signedDelta(_bearing, 90), 1e-6));
    expect(s.aligned, isFalse);
    expect(s.needsCalibration, isFalse);
  });

  test('wrap 359 -> 1 smooths without a jump', () async {
    final (c, ctl) = await _make(saved: _cairo);
    await _send(ctl, const CompassReading(heading: 359));
    await _send(ctl, const CompassReading(heading: 1));
    final s = c.read(qiblaStateProvider) as QiblaLive;
    expect(signedDelta(s.smoothedHeading, 0).abs(), lessThan(1));
  });

  test('poor accuracy asks for calibration', () async {
    final (c, ctl) = await _make(saved: _cairo);
    await _send(ctl, const CompassReading(heading: 10, accuracy: 40));
    expect((c.read(qiblaStateProvider) as QiblaLive).needsCalibration, isTrue);
  });

  test('alignment follows hysteresis', () async {
    final (c, ctl) = await _make(saved: _cairo);
    await _send(ctl, CompassReading(heading: _bearing - 2));
    expect((c.read(qiblaStateProvider) as QiblaLive).aligned, isTrue);
    await _send(ctl, CompassReading(heading: _bearing - 5));
    expect((c.read(qiblaStateProvider) as QiblaLive).aligned, isTrue);
    await _send(ctl, CompassReading(heading: _bearing - 20));
    expect((c.read(qiblaStateProvider) as QiblaLive).aligned, isFalse);
  });

  test('location set later switches state without restart', () async {
    final (c, ctl) = await _make();
    expect(c.read(qiblaStateProvider), isA<QiblaNeedsLocation>());
    await c.read(savedLocationProvider.notifier).set(_cairo);
    await _send(ctl, const CompassReading(heading: 0));
    expect(c.read(qiblaStateProvider), isA<QiblaLive>());
  });
}
