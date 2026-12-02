import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart' show toArabicDigits;
import 'quran_providers.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final marks = ref.watch(bookmarksProvider);
    final surahs = ref.watch(surahsProvider).value ?? const [];

    final items =
        marks.map((k) {
          final p = k.split(':');
          return (int.parse(p[0]), int.parse(p[1]));
        }).toList()..sort(
          (a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.bookmarksTitle)),
      body: items.isEmpty
          ? Center(child: Text(l.noBookmarks))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final (s, a) = items[i];
                final name =
                    surahs.where((x) => x.number == s).firstOrNull?.nameAr ??
                    '$s';
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(Icons.bookmark),
                    title: Text(l.surahAyah(name, toArabicDigits('$a'))),
                    trailing: IconButton(
                      tooltip: l.bookmarkRemove,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          ref.read(bookmarksProvider.notifier).toggle(s, a),
                    ),
                    onTap: () => context.push('/quran/$s?ayah=$a'),
                  ),
                );
              },
            ),
    );
  }
}
