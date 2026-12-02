import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/duas_models.dart';

final duaCategoriesProvider = FutureProvider<List<DuaCategory>>(
  (ref) => loadDuaCategories(rootBundle),
);

final duasProvider = FutureProvider.family<List<Dua>, String>((
  ref,
  categoryId,
) async {
  final cats = await ref.watch(duaCategoriesProvider.future);
  final cat = cats.where((c) => c.id == categoryId).firstOrNull;
  if (cat == null || !cat.available) {
    throw StateError('Unknown or unavailable dua category: $categoryId');
  }
  return loadDuas(rootBundle, cat);
});
