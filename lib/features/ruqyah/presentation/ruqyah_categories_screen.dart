import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'ruqyah_providers.dart';

class RuqyahCategoriesScreen extends ConsumerWidget {
  const RuqyahCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cats = ref.watch(ruqyahCategoriesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.ruqyahTitle)),
      body: cats.when(
        data: (list) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final c = list[i];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                enabled: c.available,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                title: Text(
                  c.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                trailing: c.available
                    ? const Icon(Icons.chevron_right)
                    : Text(
                        l.soon,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontSize: 12),
                      ),
                onTap: c.available
                    ? () => context.push('/ruqyah/${c.id}')
                    : null,
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
      ),
    );
  }
}
