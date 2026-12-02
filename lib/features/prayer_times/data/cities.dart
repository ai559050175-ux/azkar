import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show AssetBundle;

class City {
  const City({
    required this.nameAr,
    required this.countryCode,
    required this.lat,
    required this.lng,
  });
  final String nameAr;
  final String countryCode;
  final double lat;
  final double lng;

  factory City.fromJson(Map<String, dynamic> j) => City(
    nameAr: j['nameAr'] as String,
    countryCode: j['countryCode'] as String,
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
  );
}

List<City> parseCities(String raw) => (jsonDecode(raw) as List)
    .map((e) => City.fromJson(e as Map<String, dynamic>))
    .toList();

Future<List<City>> loadCities(AssetBundle bundle) async =>
    parseCities(await bundle.loadString('assets/data/cities.json'));

double _km(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * pi / 180;
  final a =
      pow(sin(rad(lat2 - lat1) / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(rad(lng2 - lng1) / 2), 2);
  return 2 * r * asin(sqrt(a));
}

/// Offline country guess: nearest listed city within [maxKm], else null.
String? countryForCoordinates(
  double lat,
  double lng,
  List<City> cities, {
  double maxKm = 600,
}) {
  City? best;
  var bestD = double.infinity;
  for (final c in cities) {
    final d = _km(lat, lng, c.lat, c.lng);
    if (d < bestD) {
      bestD = d;
      best = c;
    }
  }
  return bestD <= maxKm ? best?.countryCode : null;
}
