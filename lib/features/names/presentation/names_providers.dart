import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../../quran/presentation/quran_providers.dart' show normalizeArabic;
import '../data/names_models.dart';

final namesProvider = FutureProvider<List<NameOfAllah>>(
  (ref) => loadNames(rootBundle),
);

final nameByIdProvider = FutureProvider.family<NameOfAllah, int>((
  ref,
  id,
) async {
  final all = await ref.watch(namesProvider.future);
  final n = all.where((e) => e.id == id).firstOrNull;
  if (n == null) throw StateError('Unknown name id: $id');
  return n;
});

final nameOfDayProvider = FutureProvider<NameOfAllah>((ref) async {
  final all = await ref.watch(namesProvider.future);
  final now = ref.watch(
    clockProvider.select((v) {
      final t = v.value;
      return t == null ? null : DateTime(t.year, t.month, t.day);
    }),
  );
  return nameOfDay(all, now ?? DateTime.now());
});

List<NameOfAllah> filterNames(List<NameOfAllah> all, String query) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return all;
  return all
      .where(
        (n) =>
            normalizeArabic(n.name).contains(q) ||
            normalizeArabic(n.nameArabic).contains(q),
      )
      .toList();
}
