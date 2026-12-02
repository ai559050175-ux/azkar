import 'package:adhan/adhan.dart';
import 'package:azkar/features/prayer_times/data/prayer_calc.dart';
import 'package:flutter_test/flutter_test.dart';

const _meccaLat = 21.4225, _meccaLng = 39.8262;

void main() {
  const m = CalculationMethod.umm_al_qura;

  test('Mecca gives five strictly increasing times', () {
    final day = computePrayerDay(
      lat: _meccaLat,
      lng: _meccaLng,
      date: DateTime(2026, 12, 2),
      method: m,
    );
    final t = PrayerName.values.map((p) => day.times[p]!).toList();
    for (var i = 1; i < t.length; i++) {
      expect(t[i].isAfter(t[i - 1]), isTrue);
    }
  });

  test('at 02:00 next prayer is same-day fajr', () {
    final n = nextPrayer(
      now: DateTime(2026, 12, 2, 2),
      lat: _meccaLat,
      lng: _meccaLng,
      method: m,
    );
    expect(n.name, PrayerName.fajr);
    expect(n.at.day, 2);
    expect(n.remaining, greaterThan(Duration.zero));
  });

  test('at 23:30 next prayer is next-day fajr', () {
    final n = nextPrayer(
      now: DateTime(2026, 12, 2, 23, 30),
      lat: _meccaLat,
      lng: _meccaLng,
      method: m,
    );
    expect(n.name, PrayerName.fajr);
    expect(n.at.day, 3);
    expect(n.remaining, greaterThan(Duration.zero));
  });

  test('at exactly asr time next prayer is maghrib', () {
    final day = computePrayerDay(
      lat: _meccaLat,
      lng: _meccaLng,
      date: DateTime(2026, 12, 2),
      method: m,
    );
    final n = nextPrayer(
      now: day.times[PrayerName.asr]!,
      lat: _meccaLat,
      lng: _meccaLng,
      method: m,
    );
    expect(n.name, PrayerName.maghrib);
  });

  test('high latitude (Tromso, midsummer) does not throw', () {
    final day = computePrayerDay(
      lat: 69.6,
      lng: 19.0,
      date: DateTime(2026, 6, 21),
      method: CalculationMethod.muslim_world_league,
    );
    expect(day.times.length, 5);
  });

  test('methodForCountry', () {
    expect(methodForCountry('SA'), CalculationMethod.umm_al_qura);
    expect(methodForCountry('EG'), CalculationMethod.egyptian);
    expect(methodForCountry('PK'), CalculationMethod.karachi);
    expect(methodForCountry(null), CalculationMethod.muslim_world_league);
    expect(methodForCountry('FR'), CalculationMethod.muslim_world_league);
  });
}
