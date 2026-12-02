import 'dart:math';

import 'package:adhan/adhan.dart';

const _makkahLat = 21.4225241;
const _makkahLng = 39.8261818;

/// Qibla bearing in degrees clockwise from true north (0–360).
double qiblaBearing(double lat, double lng) {
  final d = Qibla(Coordinates(lat, lng)).direction;
  if (!d.isFinite) return 0;
  return (d % 360 + 360) % 360;
}

double distanceToMakkahKm(double lat, double lng) {
  const r = 6371.0;
  double rad(double x) => x * pi / 180;
  final a =
      pow(sin(rad(_makkahLat - lat) / 2), 2) +
      cos(rad(lat)) *
          cos(rad(_makkahLat)) *
          pow(sin(rad(_makkahLng - lng) / 2), 2);
  return 2 * r * asin(sqrt(a.clamp(0.0, 1.0)));
}

/// Degrees to turn from [heading] to reach [qibla], in (-180, 180];
/// positive means clockwise.
double signedDelta(double qibla, double heading) {
  var d = (qibla - heading) % 360;
  if (d > 180) d -= 360;
  if (d <= -180) d += 360;
  return d;
}

const _labels = [
  'شمال',
  'شمال شرق',
  'شرق',
  'جنوب شرق',
  'جنوب',
  'جنوب غرب',
  'غرب',
  'شمال غرب',
];

String compassLabelAr(double deg) {
  final n = ((deg % 360) + 360) % 360;
  return _labels[((n + 22.5) % 360) ~/ 45];
}

/// Circular low-pass filter so 359° -> 1° moves 2°, not 358°.
double smoothHeading(double? prev, double next, {double alpha = 0.25}) {
  if (prev == null) return next;
  final d = signedDelta(next, prev);
  return ((prev + alpha * d) % 360 + 360) % 360;
}

/// Aligned when |delta| <= 3°; stays aligned until |delta| > 6°.
class AlignmentTracker {
  bool _aligned = false;

  bool update(double deltaDeg) {
    final a = deltaDeg.abs();
    if (_aligned) {
      if (a > 6) _aligned = false;
    } else if (a <= 3) {
      _aligned = true;
    }
    return _aligned;
  }
}
