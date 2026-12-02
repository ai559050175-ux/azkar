import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../data/tasbeeh_models.dart';
import '../data/tasbeeh_store.dart';

const defaultTasbeehId = 't1';

final tasbeehListProvider = FutureProvider<List<Tasbeeh>>(
  (ref) => loadTasbeeh(rootBundle),
);

class TasbeehState {
  const TasbeehState({
    required this.selectedId,
    required this.count,
    required this.goal,
    required this.dailyTotal,
  });
  final String selectedId;
  final int count;
  final int goal;
  final int dailyTotal;

  /// 0 when count is 0; full at every positive multiple of the goal.
  double get ringProgress =>
      count == 0 ? 0 : (count % goal == 0 ? 1.0 : (count % goal) / goal);

  TasbeehState copyWith({
    String? selectedId,
    int? count,
    int? goal,
    int? dailyTotal,
  }) => TasbeehState(
    selectedId: selectedId ?? this.selectedId,
    count: count ?? this.count,
    goal: goal ?? this.goal,
    dailyTotal: dailyTotal ?? this.dailyTotal,
  );
}

class TasbeehNotifier extends Notifier<TasbeehState> {
  TasbeehStore get _store => TasbeehStore(ref.read(sharedPrefsProvider));
  DateTime get _now => ref.read(clockProvider).value ?? DateTime.now();

  @override
  TasbeehState build() {
    // Rebuild when the local date changes (daily total resets).
    ref.watch(
      clockProvider.select((v) {
        final t = v.value;
        return t == null ? null : '${t.year}-${t.month}-${t.day}';
      }),
    );
    final store = _store;
    final id = store.readSelected() ?? defaultTasbeehId;
    return TasbeehState(
      selectedId: id,
      count: store.readCount(id),
      goal: store.readGoal(),
      dailyTotal: store.readDailyTotal(_now),
    );
  }

  /// Returns true when the new count is a positive multiple of the goal.
  Future<bool> tap() async {
    final next = state.copyWith(
      count: state.count + 1,
      dailyTotal: state.dailyTotal + 1,
    );
    state = next;
    await _store.writeCount(next.selectedId, next.count);
    await _store.writeDailyTotal(_now, next.dailyTotal);
    return next.count % next.goal == 0;
  }

  Future<void> select(String id) async {
    await _store.writeSelected(id);
    state = state.copyWith(selectedId: id, count: _store.readCount(id));
  }

  Future<void> setGoal(int goal) async {
    final g = goal.clamp(minGoal, maxGoal);
    await _store.writeGoal(g);
    state = state.copyWith(goal: g);
  }

  Future<void> reset() async {
    await _store.writeCount(state.selectedId, 0);
    state = state.copyWith(count: 0);
  }
}

final tasbeehProvider = NotifierProvider<TasbeehNotifier, TasbeehState>(
  TasbeehNotifier.new,
);
