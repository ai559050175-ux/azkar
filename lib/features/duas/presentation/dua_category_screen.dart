import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'duas_providers.dart';
import 'widgets/dua_card.dart';

class DuaCategoryScreen extends ConsumerWidget {
  const DuaCategoryScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(duasProvider(categoryId));
    final title =
        ref
            .watch(duaCategoriesProvider)
            .value
            ?.where((c) => c.id == categoryId)
            .firstOrNull
            ?.title ??
        l.duas;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => DuaCard(dua: items[i]),
        ),
      ),
    );
  }
}
