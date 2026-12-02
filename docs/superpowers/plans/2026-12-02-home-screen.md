# Home Screen Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the "prayer first" home screen: hijri date + next-prayer countdown card, five-prayer strip, ayah of the day, and four shortcuts, working offline with a manual-city fallback.

**Architecture:** Pure Dart functions (prayer calculation, next-prayer selection, hijri formatting, daily-ayah index) are tested first and kept free of Flutter. Riverpod providers wrap them with location and a one-second ticker. The screen only reads providers.

**Tech Stack:** Flutter (material_ui imports), flutter_riverpod, adhan, hijri, geolocator, shared_preferences, go_router.

**Spec:** `docs/superpowers/specs/2026-12-02-home-screen-design.md`

## Global Constraints

- Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart` (this Flutter version deprecates it).
- Arabic RTL only; strings go in `lib/l10n/app_ar.arb`, accessed via `AppLocalizations.of(context)` (non-nullable).
- Brand gold `#C59B27` is decorative only; gold text on white uses `#8A6A0A`.
- Functional text is at least 11px.
- Works offline; no network calls.
- Location permission is never requested before an in-app explanation screen/dialog is accepted.
- Ayah and dua text is never typed from memory; it comes from the verified source file (see Task 2).

## Review Focus

- Location permission denied, denied forever, or GPS off → "حدّد مدينتك" card appears and times still show once a city is picked.
- Time after Isha (e.g. 23:30) → next prayer is tomorrow's Fajr, countdown positive.
- Time before Fajr (e.g. 02:00) → next prayer is today's Fajr.
- Device clock/date changes (midnight rollover, timezone change) → today's times recomputed, not stale.
- High latitudes (e.g. Tromsø, 69.6N) → adhan `HighLatitudeRule` set, no crash or NaN times.
- Last saved location exists but GPS is slow → times show immediately from saved location.

---

### Task 1: Prayer calculation core

**Files:**
- Create: `lib/features/prayer_times/data/prayer_calc.dart`
- Test: `test/features/prayer_times/prayer_calc_test.dart`

**Interfaces:**
- Produces:
  - `enum PrayerName { fajr, dhuhr, asr, maghrib, isha }`
  - `class PrayerDay { final Map<PrayerName, DateTime> times; }`
  - `PrayerDay computePrayerDay({required double lat, required double lng, required DateTime date, required CalculationMethod method})` — local times for `date`, high-latitude rule set to `HighLatitudeRule.twilight_angle`.
  - `class NextPrayer { final PrayerName name; final DateTime at; final Duration remaining; }`
  - `NextPrayer nextPrayer({required DateTime now, required double lat, required double lng, required CalculationMethod method})` — computes today and tomorrow internally.
  - `CalculationMethod methodForCountry(String? isoCode)` — `SA`→`umm_al_qura`, `EG`→`egyptian`, `AE`/`QA`/`KW`→ their adhan methods (`dubai`, `qatar`, `kuwait`), `PK`/`IN`/`BD`→`karachi`, everything else/null→`muslim_world_league`.

- [ ] **Step 1: Write failing tests** in `prayer_calc_test.dart`: (a) Mecca on 2026-12-02 gives five strictly increasing times; (b) `nextPrayer` at 02:00 returns `fajr` same day; (c) at 23:30 returns `fajr` of the next day with `remaining > Duration.zero`; (d) at exactly Asr time returns `maghrib`; (e) Tromsø (69.6, 19.0) on 2026-06-21 yields five times with no exceptions; (f) `methodForCountry('SA') == CalculationMethod.umm_al_qura` and `methodForCountry(null) == CalculationMethod.muslim_world_league`.
- [ ] **Step 2: Run** `flutter test test/features/prayer_times/prayer_calc_test.dart` — Expected: FAIL (file missing).
- [ ] **Step 3: Implement** the signatures above using `adhan`'s `PrayerTimes` and `CalculationParameters`; the next prayer is the first time strictly after `now`, else tomorrow's Fajr.
- [ ] **Step 4: Run** the same command — Expected: all PASS.
- [ ] **Step 5: Commit** `git add lib/features/prayer_times test && git commit -m "feat: prayer calculation core"` (skip if the folder is not yet a git repo; run `git init` first only if the user agrees).

### Task 2: Hijri date and ayah of the day

**Files:**
- Create: `lib/features/home/data/hijri_format.dart`, `lib/features/home/data/daily_ayah.dart`
- Create: `assets/data/quran/daily_ayahs.json`
- Test: `test/features/home/hijri_format_test.dart`, `test/features/home/daily_ayah_test.dart`

**Interfaces:**
- Produces:
  - `String formatHijri(DateTime date, {int adjustDays = 0})` → e.g. `٢٥ جمادى الأولى ١٤٤٨ هـ` using Arabic-Indic digits and Arabic month names.
  - `class DailyAyah { final String text; final String surah; final int ayahNumber; }`
  - `DailyAyah ayahForDate(List<DailyAyah> ayahs, DateTime date)` — index = day-of-year % `ayahs.length`.
  - `Future<List<DailyAyah>> loadDailyAyahs(AssetBundle bundle)` reading `assets/data/quran/daily_ayahs.json`.

- [ ] **Step 1: Write failing tests**: `formatHijri(DateTime(2026,12,2))` contains `هـ`, uses no ASCII digits, and `adjustDays: 1` yields the next day's string; `ayahForDate` returns the same ayah for the same date, a different one on consecutive days, and wraps at list length (day 366 with a list of 7); empty list throws `ArgumentError`.
- [ ] **Step 2: Run** `flutter test test/features/home` — Expected: FAIL.
- [ ] **Step 3: Implement** both files; Arabic month names array in `hijri_format.dart`.
- [ ] **Step 4: Source the ayah data.** Ask the user's permission to download the Uthmani text from Tanzil (state file name, source, size), then build `daily_ayahs.json` (20–30 well-known reassurance/remembrance ayahs, each with surah name and number) from that file by script. Do not type ayah text by hand.
- [ ] **Step 5: Run** `flutter test test/features/home` — Expected: PASS; also a test that every entry in the JSON has non-empty `text`, `surah`, and `ayahNumber > 0`.
- [ ] **Step 6: Commit** `feat: hijri formatting and daily ayah`.

### Task 3: Location and manual city

**Files:**
- Create: `lib/features/prayer_times/data/location_repository.dart`, `lib/features/prayer_times/data/cities.dart`
- Create: `assets/data/cities.json` (name_ar, country iso, lat, lng; ~40 Arab/Muslim-world capitals and large cities)
- Test: `test/features/prayer_times/location_repository_test.dart`

**Interfaces:**
- Produces:
  - `class SavedLocation { final double lat, lng; final String label; final String? countryCode; }` with `toJson`/`fromJson`.
  - `enum LocationStatus { ready, needsPermission, denied, serviceOff }`
  - `class LocationRepository { LocationRepository(SharedPreferences prefs); SavedLocation? readSaved(); Future<void> save(SavedLocation l); Future<LocationStatus> status(); Future<SavedLocation?> detect(); }` — `detect()` uses `Geolocator.getCurrentPosition` only when permission is already granted; `requestPermission()` is a separate method called after the user accepts the explanation.
  - `Future<List<City>> loadCities(AssetBundle bundle)`; `class City { nameAr, countryCode, lat, lng }`.

- [ ] **Step 1: Write failing tests** (with `SharedPreferences.setMockInitialValues`): save then `readSaved()` round-trips; `readSaved()` returns null when nothing is saved; corrupt JSON in prefs returns null, no throw; cities JSON parses and every lat/lng is within valid ranges.
- [ ] **Step 2: Run** `flutter test test/features/prayer_times/location_repository_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** the repository and cities; handle Android/iOS permission strings: add location usage descriptions to `ios/Runner/Info.plist` (`NSLocationWhenInUseUsageDescription`, in Arabic) and `ACCESS_COARSE_LOCATION`/`ACCESS_FINE_LOCATION` to `android/app/src/main/AndroidManifest.xml`.
- [ ] **Step 4: Run** the test file — Expected: PASS.
- [ ] **Step 5: Commit** `feat: location repository and cities`.

### Task 4: Providers and countdown ticker

**Files:**
- Create: `lib/features/prayer_times/presentation/prayer_providers.dart`, `lib/features/home/presentation/home_providers.dart`
- Test: `test/features/prayer_times/prayer_providers_test.dart`

**Interfaces:**
- Consumes: Task 1 (`nextPrayer`, `computePrayerDay`, `methodForCountry`), Task 2 (`formatHijri`, `ayahForDate`, loaders), Task 3 (`LocationRepository`, `SavedLocation`).
- Produces:
  - `clockProvider` — `StreamProvider<DateTime>` emitting `DateTime.now()` every second (overridable in tests).
  - `savedLocationProvider` — `NotifierProvider<…, SavedLocation?>` with `set(SavedLocation)`; initial value from `readSaved()`.
  - `prayerStateProvider` — `Provider<PrayerState>` where `sealed class PrayerState` has `PrayerNeedsLocation`, `PrayerReady({required PrayerDay today, required NextPrayer next, required SavedLocation location})`.
  - `hijriTextProvider`, `dailyAyahProvider` (`FutureProvider<DailyAyah>`).

- [ ] **Step 1: Write failing tests** using `ProviderContainer` with overridden `clockProvider` and location: no saved location → `PrayerNeedsLocation`; saved Mecca + clock 02:00 → `PrayerReady` with `next.name == fajr`; advancing the clock past midnight changes `today` to the new date; setting a location updates the state without restart.
- [ ] **Step 2: Run** `flutter test test/features/prayer_times/prayer_providers_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** providers; `today` is recomputed only when the date or location changes (not every second); only `next.remaining` changes each tick.
- [ ] **Step 4: Run** the test file — Expected: PASS.
- [ ] **Step 5: Commit** `feat: prayer and home providers`.

### Task 5: Home UI

**Files:**
- Modify: `lib/features/home/presentation/home_screen.dart` (replace the temporary theme-check screen; keep the dark-mode toggle in the AppBar)
- Create: `lib/features/home/presentation/widgets/{next_prayer_card,prayer_strip,ayah_card,shortcuts_grid,choose_city_card}.dart`
- Modify: `lib/l10n/app_ar.arb` (labels: الفجر، الظهر، العصر، المغرب، العشاء، الصلاة القادمة، آية اليوم، المصحف، الأذكار، العبادات، القبلة، حدّد مدينتك، رسالة شرح إذن الموقع)
- Modify: `lib/core/theme/app_colors.dart` (add `goldText = Color(0xFF8A6A0A)`)
- Test: `test/features/home/home_screen_test.dart`

**Interfaces:**
- Consumes: Task 4 providers.
- Produces: `HomeScreen`; shortcut taps navigate with `context.go` to `/quran`, `/azkar`, `/worship`, `/qibla` (routes registered in `app_router.dart` as placeholder screens showing the section title — real screens come in later steps).

- [ ] **Step 1: Write failing widget tests** (override providers, `Locale('ar')`): ready state shows hijri text, the next prayer name, `01:24:50`-style countdown in Arabic-Indic digits, five prayer labels with the next one highlighted; needs-location state shows "حدّد مدينتك" and no countdown; tapping the card opens the city list and picking a city updates the screen; text scales up to 1.5× without overflow errors.
- [ ] **Step 2: Run** `flutter test test/features/home/home_screen_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** the widgets following the approved layout: teal hero card (`AppColors.primary`) with white text, strip, ayah card in the Uthmani font family constant `AppTheme.quranFontFamily` (fallback to Cairo until the font file is added), 2×2 shortcut grid.
- [ ] **Step 4: Add location explanation flow:** a dialog explaining why location is needed, then `LocationRepository.requestPermission()`; on denial or GPS off show `choose_city_card`.
- [ ] **Step 5: Run** `flutter test` and `flutter analyze` — Expected: all pass, no errors.
- [ ] **Step 6: Commit** `feat: home screen`.

### Task 6: Visual verification

- [ ] **Step 1:** `flutter build web`, serve `build/web`, open in the browser pane; check light and dark modes at a phone width (390px) and with a saved city.
- [ ] **Step 2:** Confirm contrast of gold text and the 11px floor visually; fix any issue found, re-run `flutter analyze`.
- [ ] **Step 3:** Report to the user with screenshots of both modes.

---

## Self-review notes

- Spec coverage: countdown, strip, ayah, shortcuts (T5); offline adhan + saved location (T3, T4); permission explanation + city fallback (T3, T5); ayah by day-of-year from a reviewed list (T2); rollover to next Fajr (T1); country-based method and hijri adjust param (T1, T2).
- Not in this plan by design: method setting UI, hijri ±1 UI, notifications, real Quran/Azkar/Worship/Qibla screens.
- Types checked across tasks: `NextPrayer`, `PrayerDay`, `SavedLocation`, `DailyAyah` names match in Interfaces blocks.
