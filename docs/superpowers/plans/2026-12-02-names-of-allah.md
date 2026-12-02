# Names of Allah Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans.

**Goal:** Names index + detail screens, a "name of the day" card on Home, and a Home shortcut.

**Architecture:** Build script trims the MIT dataset into one JSON asset; pure model/selection logic → providers → two screens + one Home card.

**Tech Stack:** Flutter (`material_ui`), flutter_riverpod, go_router.

**Spec:** `docs/superpowers/specs/2026-12-02-names-of-allah-design.md`

## Global Constraints
`package:material_ui/material_ui.dart` only; Arabic RTL via `AppLocalizations`; text ≥ 11px; no overflow at 1.5×; offline; texts copied by script, never typed; `source: null` → no source line; ask before downloading (JSON ≈430 KB + LICENSE ≈1 KB from GitHub `rn0x/Names_Of_Allah_Json`).

## Review Focus
- Exactly 99 names, ids 1..99 contiguous, unique, non-empty name and meaning.
- Name of the day is stable within a date, changes next day, wraps after 99.
- Search matches with or without diacritics and alef variants; empty query shows all; no match shows an empty message.
- Evidence with null source shows the text without a source line; empty evidence list hides its section.
- Unknown id (0, 100, non-numeric) → load error screen.
- Prev disabled on 1, next disabled on 99.
- Long explanation and 7-tile Home grid have no overflow at 1.5×.

### Task 1: Data and models
**Files:** Create `tool/build_names_data.py` (reads the downloaded JSON, writes `assets/data/names_of_allah.json` as `[{id,name,nameArabic,meaning,explanation,quran:[{text,source?}],hadith:[{text,source?}],related:[names]}]`, asserting 99 contiguous ids), `assets/data/names_SOURCES.md` + `assets/data/LICENSE-names-of-allah.txt`, `lib/features/names/data/names_models.dart` (`NameOfAllah`, `Evidence{text,source?}`, `parseNames`, `loadNames(AssetBundle)`, `nameOfDay(List<NameOfAllah>, DateTime)`); Test `test/features/names/names_data_test.dart`.
- [ ] **Step 1:** ask permission, then download the JSON and LICENSE into the scratchpad.
- [ ] **Step 2: Failing tests:** 99 names, ids contiguous and unique, name/meaning non-empty; `nameOfDay` stable for a date, different next day, wraps (day 100 → same as day 1 of a 99-list), empty list throws `ArgumentError`; evidence with missing source parses to `source == null`.
- [ ] **Step 3:** run the script, implement models → PASS.

### Task 2: Providers and search
**Files:** Create `lib/features/names/presentation/names_providers.dart`; Test `test/features/names/names_providers_test.dart`.
- Produces: `namesProvider` (`FutureProvider<List<NameOfAllah>>`), `nameByIdProvider` (`FutureProvider.family<NameOfAllah,int>`; `StateError` outside 1..99), `nameOfDayProvider` (uses `clockProvider` date), `filterNames(List<NameOfAllah>, String q)` using `normalizeArabic` from the Quran providers.
- [ ] Failing tests: unknown id errors; `filterNames` finds «الرحمن» by «رحمن» and by diacritized input; empty query returns all; gibberish returns none; name of day changes when the clock date changes.
- [ ] Implement → PASS.

### Task 3: Screens, Home card and wiring
**Files:** Create `lib/features/names/presentation/{names_index_screen,name_detail_screen}.dart`, `lib/features/home/presentation/widgets/name_of_day_card.dart`; Modify `home_screen.dart` (card under the ayah card), `shortcuts_grid.dart` (7th tile), `app_router.dart` (`/names`, `/names/:id`), `app_ar.arb`; Test `test/features/names/names_screens_test.dart`.
- [ ] Failing tests: index lists names and search filters, empty message on no match; detail shows meaning, evidence sections hidden when empty, null source shows no source line, prev disabled on 1, next disabled on 99, copy writes name + meaning; unknown id shows load error; home card shows today's name and meaning; Home grid contains «أسماء الله الحسنى»; no overflow at 1.5× for index, detail (long explanation) and Home.
- [ ] Implement; `flutter test` + `flutter analyze` clean.

### Task 4: Visual check
- [ ] Build web, open `/#/names`, a detail page and Home at 390px; fix issues; re-run tests.
