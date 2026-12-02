import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedLocation {
  const SavedLocation({
    required this.lat,
    required this.lng,
    required this.label,
    this.countryCode,
  });
  final double lat;
  final double lng;
  final String label;
  final String? countryCode;

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'label': label,
    'countryCode': countryCode,
  };

  factory SavedLocation.fromJson(Map<String, dynamic> j) => SavedLocation(
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    label: j['label'] as String,
    countryCode: j['countryCode'] as String?,
  );
}

enum LocationStatus { ready, needsPermission, denied, serviceOff }

const _key = 'saved_location';

class LocationRepository {
  LocationRepository(this._prefs);
  final SharedPreferences _prefs;

  SavedLocation? readSaved() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return SavedLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(SavedLocation l) =>
      _prefs.setString(_key, jsonEncode(l.toJson()));

  Future<LocationStatus> status() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationStatus.serviceOff;
    }
    switch (await Geolocator.checkPermission()) {
      case LocationPermission.denied:
        return LocationStatus.needsPermission;
      case LocationPermission.deniedForever:
        return LocationStatus.denied;
      default:
        return LocationStatus.ready;
    }
  }

  /// Call only after the user accepted the in-app explanation.
  Future<LocationStatus> requestPermission() async {
    await Geolocator.requestPermission();
    return status();
  }

  /// Returns null unless permission is already granted and GPS is on.
  Future<({double lat, double lng})?> detect() async {
    if (await status() != LocationStatus.ready) return null;
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
      return (lat: p.latitude, lng: p.longitude);
    } catch (_) {
      return null;
    }
  }
}
