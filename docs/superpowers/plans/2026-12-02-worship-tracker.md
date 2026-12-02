# Worship Tracker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans.

**Goal:** Daily worship checklist with week strip, streak, editable past days, and auto-tick from azkar completion.

**Architecture:** Pure log logic + prefs-backed store → Riverpod notifier (selected day, toggle) → one screen; a small glue call from the azkar category screen.

**Tech Stack:** Flutter (`material_ui`), flutter_riverpod, go_router, shared_preferences.

**Spec:** `docs/superpowers/specs/2026-12-02-worship-tracker-design.md`

## Global Constraints
`package:material_ui/material_ui.dart` only; Arabic RTL via `AppLocalizations`; text ≥ 11px; no overflow at 1.5×; offline; local device date.

## Review Focus
- Day changes while the app is open → "today" moves; yesterday's log untouched.
- Streak: today incomplete does not break it; a missed day does; today complete extends it.
- Fasting never counts toward the 8-item ring or the streak.
- Corrupt/empty log → empty, no crash; log pruned to 400 days.
- Future day cannot be selected or edited.
- Azkar auto-tick fires only when the LAST dhikr completes, only for that category; resetting azkar leaves the tick.
- Editing a past day doesn't change today's ring.

### Task 1: Log logic and store
**Files:** Create `lib/features/worship/data/{worship_items,worship_store}.dart`; Test `test/features/worship/worship_store_test.dart`.
- Produces: `const coreItems` (8 ids) and `const allItems` (+`fasting`); `String dayKey(DateTime)` (`yyyy-MM-dd`); `double completion(Set<String> done)` (core items done / 8); `int streak(Map<String,Set<String>> log, DateTime today)` (all 5 prayers); `class WorshipStore(SharedPreferences)` with `Map<String,Set<String>> readLog()`, `Set<String> readDay(DateTime)`, `Future<void> setDone(DateTime,String id,bool done)` (ignores unknown ids; prunes >400 days).
- [ ] Failing tests for: completion values (0, 4/8, 1.0, fasting ignored); streak rules (empty→0; today incomplete + yesterday complete→1; gap breaks; today complete extends); store round-trip; unknown id ignored; corrupt JSON → empty; pruning keeps the newest 400 days.
- [ ] Implement → PASS.

### Task 2: Providers and azkar glue
**Files:** Create `lib/features/worship/presentation/worship_providers.dart`; Modify `lib/features/azkar/presentation/azkar_category_screen.dart` (after a tap, if every dhikr is done, call `markAzkarDone(categoryId)`); Test `test/features/worship/worship_providers_test.dart`.
- Produces: `worshipProvider` (`NotifierProvider<…, WorshipState>`; `WorshipState{DateTime today, DateTime selected, Map<String,Set<String>> log}` with getters `selectedDone`, `selectedCompletion`, `streakDays`, `weekDays` (7 days oldest→today)); notifier methods `select(DateTime)` (rejects future days), `toggle(String id)`, `markAzkarDone(String categoryId)` (`morning`→`azkar_morning`, `evening`→`azkar_evening`, others ignored; only sets true for TODAY). Rebuilds when the local date changes via `clockProvider`.
- [ ] Failing tests: toggle on/off persists; editing a past day leaves today untouched; selecting a future day is rejected; day change moves `today` and keeps the log; `markAzkarDone('morning')` ticks only `azkar_morning` for today and `markAzkarDone('x')` does nothing; azkar tap glue: completing only the last dhikr triggers the tick (widget test with overridden lists in the existing azkar test style).
- [ ] Implement → PASS.

### Task 3: Screen and wiring
**Files:** Create `lib/features/worship/presentation/worship_screen.dart`; Modify `app_router.dart` (replace `/worship` placeholder), `app_ar.arb` (titles, sections, labels, streak text, weekday letters via `DateFormat`-free Arabic list); Test `test/features/worship/worship_screen_test.dart`.
- [ ] Failing tests: header shows today's ring text «٠ / ٨» and streak; tapping a prayer updates the ring and persists; fasting toggles without changing the ring; tapping a past day in the strip shows that day's state and edits it; future days not tappable; no overflow at 1.5×.
- [ ] Implement; `flutter test` + `flutter analyze` clean.

### Task 4: Visual check
- [ ] Build web, open `/#/worship` at 390px, light and dark; fix issues; re-run tests.
