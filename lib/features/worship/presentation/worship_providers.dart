import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../data/worship_items.dart';
import '../data/worship_store.dart';

class WorshipState {
  const WorshipState({
    required this.today,
    required this.selected,
    required this.log,
  });
  final DateTime today;
  final DateTime selected;
  final Map<String, Set<String>> log;

  Set<String> get selectedDone => log[dayKey(selected)] ?? const {};
  double get selectedCompletion => completionOf(selectedDone);
  int get streakDays => streak(log, today);

  /// The last 7 days, oldest first, ending today.
  List<DateTime> get weekDays => [
    for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
  ];

  double completionFor(DateTime d) => completionOf(log[dayKey(d)] ?? const {});
}

const _azkarMap = {'morning': 'azkar_morning', 'evening': 'azkar_evening'};

class WorshipNotifier extends Notifier<WorshipState> {
  WorshipStore get _store => WorshipStore(ref.read(sharedPrefsProvider));
  DateTime get _today =>
      dateOnly(ref.read(clockProvider).value ?? DateTime.now());

  @override
  WorshipState build() {
    // Rebuild when the local date changes: today moves, selection resets.
    ref.watch(
      clockProvider.select((v) {
        final t = v.value;
        return t == null ? null : dayKey(t);
      }),
    );
    final today = _today;
    return WorshipState(today: today, selected: today, log: _store.readLog());
  }

  void select(DateTime day) {
    final d = dateOnly(day);
    if (d.isAfter(state.today)) return;
    state = WorshipState(today: state.today, selected: d, log: state.log);
  }

  Future<void> toggle(String id) async {
    final day = state.selected;
    final on = !state.selectedDone.contains(id);
    await _store.setDone(day, id, on);
    state = WorshipState(
      today: state.today,
      selected: day,
      log: _store.readLog(),
    );
  }

  /// Auto-tick when the last dhikr of a category is completed. Always today.
  Future<void> markAzkarDone(String categoryId) async {
    final id = _azkarMap[categoryId];
    if (id == null) return;
    await _store.setDone(state.today, id, true);
    state = WorshipState(
      today: state.today,
      selected: state.selected,
      log: _store.readLog(),
    );
  }
}

final worshipProvider = NotifierProvider<WorshipNotifier, WorshipState>(
  WorshipNotifier.new,
);
