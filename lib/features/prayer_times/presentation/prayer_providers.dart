import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cities.dart';
import '../data/location_repository.dart';
import '../data/prayer_calc.dart';

/// Overridden in main() with the real instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override sharedPrefsProvider'),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepository(ref.watch(sharedPrefsProvider)),
);

/// Emits the current time every second. Overridable in tests.
final clockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

class SavedLocationNotifier extends Notifier<SavedLocation?> {
  @override
  SavedLocation? build() => ref.watch(locationRepositoryProvider).readSaved();

  Future<void> set(SavedLocation l) async {
    await ref.read(locationRepositoryProvider).save(l);
    state = l;
  }
}

final savedLocationProvider =
    NotifierProvider<SavedLocationNotifier, SavedLocation?>(
      SavedLocationNotifier.new,
    );

final citiesProvider = FutureProvider<List<City>>(
  (ref) => loadCities(rootBundle),
);

sealed class PrayerState {
  const PrayerState();
}

class PrayerNeedsLocation extends PrayerState {
  const PrayerNeedsLocation();
}

class PrayerReady extends PrayerState {
  const PrayerReady({
    required this.today,
    required this.next,
    required this.location,
  });
  final PrayerDay today;
  final NextPrayer next;
  final SavedLocation location;
}

final prayerStateProvider = Provider<PrayerState>((ref) {
  final loc = ref.watch(savedLocationProvider);
  if (loc == null) return const PrayerNeedsLocation();
  final now = ref.watch(clockProvider).value ?? DateTime.now();
  final method = methodForCountry(loc.countryCode);
  return PrayerReady(
    today: computePrayerDay(
      lat: loc.lat,
      lng: loc.lng,
      date: now,
      method: method,
    ),
    next: nextPrayer(now: now, lat: loc.lat, lng: loc.lng, method: method),
    location: loc,
  );
});
