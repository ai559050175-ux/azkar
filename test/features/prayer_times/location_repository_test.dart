import 'dart:convert';
import 'dart:io';

import 'package:azkar/features/prayer_times/data/cities.dart';
import 'package:azkar/features/prayer_times/data/location_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('save then readSaved round-trips', () async {
    final repo = LocationRepository(prefs);
    await repo.save(
      const SavedLocation(
        lat: 21.4,
        lng: 39.8,
        label: 'مكة',
        countryCode: 'SA',
      ),
    );
    final r = repo.readSaved()!;
    expect(r.lat, 21.4);
    expect(r.label, 'مكة');
    expect(r.countryCode, 'SA');
  });

  test('readSaved is null when empty', () {
    expect(LocationRepository(prefs).readSaved(), isNull);
  });

  test('corrupt saved JSON returns null without throwing', () async {
    await prefs.setString('saved_location', '{not json');
    expect(LocationRepository(prefs).readSaved(), isNull);
  });

  test('cities asset parses with valid coordinates', () {
    final cities = parseCities(
      File('assets/data/cities.json').readAsStringSync(),
    );
    expect(cities.length, greaterThan(20));
    for (final c in cities) {
      expect(c.lat, inInclusiveRange(-90, 90));
      expect(c.lng, inInclusiveRange(-180, 180));
      expect(c.nameAr, isNotEmpty);
    }
    expect(
      jsonDecode(File('assets/data/cities.json').readAsStringSync()),
      isList,
    );
  });

  test('countryForCoordinates finds nearest city country within range', () {
    final cities = parseCities(
      File('assets/data/cities.json').readAsStringSync(),
    );
    expect(countryForCoordinates(21.5, 39.9, cities), 'SA');
    expect(countryForCoordinates(-40, -100, cities), isNull);
  });
}
