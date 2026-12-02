import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'ruqyah_providers.dart';
import 'widgets/ruqyah_card.dart';

class RuqyahCategoryScreen extends ConsumerWidget {
  const RuqyahCategoryScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = ref.watch(ruqyahItemsProvider(categoryId));
    final title =
        ref
            .watch(ruqyahCategoriesProvider)
            .value
            ?.where((c) => c.id == categoryId)
            .firstOrNull
            ?.title ??
        l.ruqyahTitle;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.ruqyahNote,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            for (final e in list) ...[
              const SizedBox(height: 12),
              RuqyahCard(item: e, quranText: categoryId == 'quran'),
            ],
          ],
        ),
      ),
    );
  }
}
