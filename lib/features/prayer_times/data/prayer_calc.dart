import 'package:adhan/adhan.dart';

enum PrayerName { fajr, dhuhr, asr, maghrib, isha }

class PrayerDay {
  const PrayerDay(this.times);
  final Map<PrayerName, DateTime> times;
}

class NextPrayer {
  const NextPrayer({
    required this.name,
    required this.at,
    required this.remaining,
  });
  final PrayerName name;
  final DateTime at;
  final Duration remaining;
}

/// Local (device time zone) prayer times for [date] at the given coordinates.
PrayerDay computePrayerDay({
  required double lat,
  required double lng,
  required DateTime date,
  required CalculationMethod method,
}) {
  final params = method.getParameters();
  // twilight_angle needs an Isha angle; umm_al_qura (interval-based) has none.
  params.highLatitudeRule = params.ishaAngle != null
      ? HighLatitudeRule.twilight_angle
      : HighLatitudeRule.seventh_of_the_night;
  PrayerTimes p;
  try {
    p = PrayerTimes(Coordinates(lat, lng), DateComponents.from(date), params);
  } on ArgumentError {
    // Polar day/night: sun never rises or sets. Use the "nearest latitude"
    // fallback (clamp to 48.5 degrees, same longitude).
    final clamped = lat.clamp(-48.5, 48.5).toDouble();
    p = PrayerTimes(
      Coordinates(clamped, lng),
      DateComponents.from(date),
      params,
    );
  }
  return PrayerDay({
    PrayerName.fajr: p.fajr,
    PrayerName.dhuhr: p.dhuhr,
    PrayerName.asr: p.asr,
    PrayerName.maghrib: p.maghrib,
    PrayerName.isha: p.isha,
  });
}

/// First prayer strictly after [now]; after Isha it is tomorrow's Fajr.
NextPrayer nextPrayer({
  required DateTime now,
  required double lat,
  required double lng,
  required CalculationMethod method,
}) {
  final today = computePrayerDay(lat: lat, lng: lng, date: now, method: method);
  for (final name in PrayerName.values) {
    final at = today.times[name]!;
    if (at.isAfter(now)) {
      return NextPrayer(name: name, at: at, remaining: at.difference(now));
    }
  }
  final tomorrow = computePrayerDay(
    lat: lat,
    lng: lng,
    date: DateTime(now.year, now.month, now.day + 1),
    method: method,
  );
  final at = tomorrow.times[PrayerName.fajr]!;
  return NextPrayer(
    name: PrayerName.fajr,
    at: at,
    remaining: at.difference(now),
  );
}

CalculationMethod methodForCountry(String? isoCode) {
  switch (isoCode?.toUpperCase()) {
    case 'SA':
      return CalculationMethod.umm_al_qura;
    case 'EG':
      return CalculationMethod.egyptian;
    case 'AE':
      return CalculationMethod.dubai;
    case 'QA':
      return CalculationMethod.qatar;
    case 'KW':
      return CalculationMethod.kuwait;
    case 'PK':
    case 'IN':
    case 'BD':
      return CalculationMethod.karachi;
    default:
      return CalculationMethod.muslim_world_league;
  }
}
