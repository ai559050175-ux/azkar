import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ruqyah_models.dart';

final ruqyahCategoriesProvider = FutureProvider<List<RuqyahCategory>>(
  (ref) => loadRuqyahCategories(rootBundle),
);

final ruqyahItemsProvider = FutureProvider.family<List<RuqyahItem>, String>((
  ref,
  categoryId,
) async {
  final cats = await ref.watch(ruqyahCategoriesProvider.future);
  final cat = cats.where((c) => c.id == categoryId).firstOrNull;
  if (cat == null || !cat.available) {
    throw StateError('Unknown or unavailable ruqyah category: $categoryId');
  }
  return loadRuqyahItems(rootBundle, cat);
});
