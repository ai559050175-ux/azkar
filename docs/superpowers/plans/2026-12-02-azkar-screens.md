# Azkar Screens Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Azkar categories screen and a category screen of separate dhikr cards with tap-anywhere counters, auto-advance, haptics, and daily saved progress.

**Architecture:** Pure models/parsing and a progress store (date rollover logic) are tested first; Riverpod providers expose them; UI reads providers only. Data comes from `assets/data/azkar/*.json` (already present).

**Tech Stack:** Flutter (`material_ui`), flutter_riverpod, go_router, shared_preferences, HapticFeedback from `flutter/services.dart`.

**Spec:** `docs/superpowers/specs/2026-12-02-azkar-screens-design.md`

## Global Constraints

- Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- Arabic RTL; strings in `lib/l10n/app_ar.arb`, via `AppLocalizations.of(context)`.
- Dhikr text is rendered exactly as in the JSON; never edited or retyped.
- Functional text at least 11px; gold text on white uses `AppColors.goldText`.
- Works offline; audio is out of scope (model keeps optional `audio` field only).
- Must not overflow at 1.5x text scale.

## Review Focus

- Day changes while the app is open or between launches → counts reset to full; yesterday's counts never shown.
- Corrupt or missing saved progress JSON → starts fresh, no crash.
- Dhikr with count 100 → exactly 100 taps to complete; displays remaining count.
- Tap on a completed card → no change (counter never negative).
- All dhikr completed → progress bar full, no auto-scroll error, no crash on empty "next".
- Category file missing/unknown id → error message screen, not a crash.
- Reset restarts only that category.

---

### Task 1: Azkar data layer

**Files:**
- Create: `lib/features/azkar/data/azkar_models.dart`, `lib/features/azkar/data/azkar_repository.dart`
- Test: `test/features/azkar/azkar_data_test.dart`

**Interfaces:**
- Produces:
  - `class Dhikr { final String id, text, countDescription, virtue, source; final int count; final String? audio; }` with `factory Dhikr.fromJson(Map<String,dynamic>)` (missing optional strings → empty string, missing `audio` → null, `count` < 1 → 1).
  - `class AzkarCategory { final String id, title, file; }` with `fromJson`.
  - `List<Dhikr> parseDhikrList(String raw)`, `List<AzkarCategory> parseCategories(String raw)`.
  - `Future<List<AzkarCategory>> loadCategories(AssetBundle b)`; `Future<List<Dhikr>> loadDhikr(AssetBundle b, AzkarCategory c)` reading `assets/data/azkar/${c.file}`.

- [ ] **Step 1: Write failing tests**: parse of the real `morning.json` yields 26 items and `evening.json` 24 with non-empty `text`, `count >= 1`, unique ids; `parseCategories` of `index.json` yields `morning` and `evening`; a dhikr JSON missing `virtue` and `audio` parses with empty virtue and null audio; `count: 0` becomes 1.
- [ ] **Step 2: Run** `flutter test test/features/azkar/azkar_data_test.dart` — Expected: FAIL (files missing).
- [ ] **Step 3: Implement** models and loaders as specified.
- [ ] **Step 4: Run** the same command — Expected: PASS.

### Task 2: Daily progress store

**Files:**
- Create: `lib/features/azkar/data/azkar_progress_store.dart`
- Test: `test/features/azkar/azkar_progress_store_test.dart`

**Interfaces:**
- Produces:
  - `class AzkarProgressStore { AzkarProgressStore(SharedPreferences prefs); Map<String,int> read(String categoryId, DateTime today); Future<void> write(String categoryId, DateTime today, Map<String,int> remaining); Future<void> clear(String categoryId); }`
  - Stored under key `azkar_progress_$categoryId` as `{"date":"yyyy-MM-dd","remaining":{id:int}}` using the **local** date. `read` returns an empty map when nothing is saved, when `date` differs from `today`, or when the JSON is corrupt. Only ids with a saved remaining count appear; callers treat a missing id as "full count".

- [ ] **Step 1: Write failing tests** (mock prefs): write then read same day round-trips; read with `today` = next day returns empty; corrupt JSON returns empty and does not throw; `clear` empties; two categories do not interfere; local date formatting is zero-padded (`2026-01-05`).
- [ ] **Step 2: Run** `flutter test test/features/azkar/azkar_progress_store_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** the store.
- [ ] **Step 4: Run** — Expected: PASS.

### Task 3: Providers

**Files:**
- Create: `lib/features/azkar/presentation/azkar_providers.dart`
- Test: `test/features/azkar/azkar_providers_test.dart`

**Interfaces:**
- Consumes: Task 1 loaders, Task 2 store, `sharedPrefsProvider` and `clockProvider` from `features/prayer_times/presentation/prayer_providers.dart`.
- Produces:
  - `categoriesProvider` (`FutureProvider<List<AzkarCategory>>`), `dhikrListProvider` (`FutureProvider.family<List<Dhikr>, String categoryId>` — throws `StateError` for unknown id).
  - `class CategoryProgress { final Map<String,int> remaining; int remainingFor(Dhikr d); bool isDone(Dhikr d); int doneCount(List<Dhikr>); int? nextIncompleteIndex(List<Dhikr> l, {int after = -1}); }`
  - `azkarProgressProvider` — `NotifierProvider.family<…, CategoryProgress, String>` with `Future<void> tap(Dhikr d)` (no-op if done; otherwise remaining-1, saved) and `Future<void> reset()`. State rebuilds when the clock's local date changes.

- [ ] **Step 1: Write failing tests** (`ProviderContainer`, mock prefs, overridden clock): tap on a count-3 dhikr three times → done, a fourth tap leaves remaining 0; count-100 dhikr needs exactly 100 taps; `reset` restores full counts for that category only; date change (clock moves to next day) → progress empty; `nextIncompleteIndex` returns the first undone after the given index, and null when all done; unknown category id → `dhikrListProvider` error.
- [ ] **Step 2: Run** `flutter test test/features/azkar/azkar_providers_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** providers.
- [ ] **Step 4: Run** — Expected: PASS.

### Task 4: Azkar UI

**Files:**
- Create: `lib/features/azkar/presentation/{azkar_categories_screen,azkar_category_screen}.dart`, `lib/features/azkar/presentation/widgets/dhikr_card.dart`
- Modify: `lib/core/router/app_router.dart` (`/azkar` → categories screen; `/azkar/:id` → category screen; remove the `/azkar` placeholder), `lib/l10n/app_ar.arb` (azkarMorning-style titles come from JSON; add: `progressOf` "{done} / {total}", `completed` "مكتمل", `tapToCount` "اضغط للعدّ", `virtueAndSource` "الفضل والمصدر", `restart` "إعادة البدء", `loadError` "تعذّر التحميل")
- Test: `test/features/azkar/azkar_screens_test.dart`

**Interfaces:**
- Consumes: Task 3 providers.
- Produces: `AzkarCategoriesScreen`, `AzkarCategoryScreen(String categoryId)`, `DhikrCard({required Dhikr dhikr, required int remaining, required VoidCallback onTap})`.

- [ ] **Step 1: Write failing widget tests** (override providers, `Locale('ar')`): categories screen lists "أذكار الصباح" and "أذكار المساء"; opening a category shows the progress "٠ / N" and N cards; tapping a count-3 card shows remaining 2 then 1; completing it shows "مكتمل" and updates progress to "١ / N"; tapping a completed card keeps the count; the virtue/source section is hidden until "الفضل والمصدر" is tapped and tapping it does not decrement; restart returns progress to "٠ / N"; unknown id shows the load error message; no overflow at 1.5x text scale.
- [ ] **Step 2: Run** `flutter test test/features/azkar/azkar_screens_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** the screens per the spec: list of cards, tap anywhere counts (virtue/source toggle consumes its own tap), `HapticFeedback.selectionClick` per tap and `HapticFeedback.mediumImpact` on completion, completed cards fade to opacity 0.6, on completion scroll to `nextIncompleteIndex(after: index)` with `Scrollable.ensureVisible`, skipped if the user is actively scrolling. Remaining count displayed in Arabic-Indic digits via `toArabicDigits`. Progress bar uses `AppColors.primary`.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze` — Expected: all pass, no errors.

### Task 5: Visual verification

- [ ] **Step 1:** `flutter build web`, serve, open at 390px; check categories → morning, tapping a card to completion, auto-scroll, reset, in light and dark.
- [ ] **Step 2:** Fix any visual issue found; re-run `flutter test` and `flutter analyze`.
- [ ] **Step 3:** Report with screenshots.

---

## Self-review notes

- Spec coverage: categories screen (T4), cards + progress bar (T4), tap counting + auto-advance + haptics (T4), collapsible virtue/source (T4), daily saved progress with rollover (T2, T3), reset (T3, T4), offline (assets), audio deferred (model only).
- Types consistent: `Dhikr`, `AzkarCategory`, `CategoryProgress` names match across Interfaces.
- Not in plan by design: other categories, audio, favorites, notifications.
