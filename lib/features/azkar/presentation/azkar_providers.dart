import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../data/azkar_models.dart';
import '../data/azkar_progress_store.dart';
import '../data/azkar_repository.dart';

final categoriesProvider = FutureProvider<List<AzkarCategory>>(
  (ref) => loadCategories(rootBundle),
);

final dhikrListProvider = FutureProvider.family<List<Dhikr>, String>((
  ref,
  categoryId,
) async {
  final cats = await ref.watch(categoriesProvider.future);
  final cat = cats.where((c) => c.id == categoryId).firstOrNull;
  if (cat == null) throw StateError('Unknown azkar category: $categoryId');
  return loadDhikr(rootBundle, cat);
});

class CategoryProgress {
  const CategoryProgress(this.remaining);
  final Map<String, int> remaining;

  int remainingFor(Dhikr d) => remaining[d.id] ?? d.count;
  bool isDone(Dhikr d) => remainingFor(d) == 0;
  int doneCount(List<Dhikr> l) => l.where(isDone).length;

  /// First undone index after [after]; wraps to the start; null if all done.
  int? nextIncompleteIndex(List<Dhikr> l, {int after = -1}) {
    for (var i = after + 1; i < l.length; i++) {
      if (!isDone(l[i])) return i;
    }
    for (var i = 0; i <= after && i < l.length; i++) {
      if (!isDone(l[i])) return i;
    }
    return null;
  }
}

class AzkarProgressNotifier extends Notifier<CategoryProgress> {
  AzkarProgressNotifier(this.categoryId);
  final String categoryId;

  AzkarProgressStore get _store =>
      AzkarProgressStore(ref.read(sharedPrefsProvider));

  DateTime get _now => ref.read(clockProvider).value ?? DateTime.now();

  @override
  CategoryProgress build() {
    // Rebuild (and so reset) when the local date changes.
    ref.watch(
      clockProvider.select((v) {
        final t = v.value;
        return t == null ? null : '${t.year}-${t.month}-${t.day}';
      }),
    );
    final now = ref.read(clockProvider).value ?? DateTime.now();
    return CategoryProgress(_store.read(categoryId, now));
  }

  Future<void> tap(Dhikr d) async {
    if (state.isDone(d)) return;
    final next = {...state.remaining, d.id: state.remainingFor(d) - 1};
    state = CategoryProgress(next);
    await _store.write(categoryId, _now, next);
  }

  Future<void> reset() async {
    state = const CategoryProgress({});
    await _store.clear(categoryId);
  }
}

final azkarProgressProvider =
    NotifierProvider.family<AzkarProgressNotifier, CategoryProgress, String>(
      AzkarProgressNotifier.new,
    );
