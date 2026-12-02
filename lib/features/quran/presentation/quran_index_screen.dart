import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart' show toArabicDigits;
import '../data/quran_models.dart';
import 'quran_providers.dart';

class QuranIndexScreen extends ConsumerStatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  ConsumerState<QuranIndexScreen> createState() => _State();
}

class _State extends ConsumerState<QuranIndexScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final surahs = ref.watch(surahsProvider);
    final last = ref.watch(lastReadProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.quran),
        actions: [
          IconButton(
            tooltip: l.bookmarksTitle,
            icon: const Icon(Icons.bookmarks_rounded),
            onPressed: () => context.push('/quran/bookmarks'),
          ),
        ],
      ),
      body: surahs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
        data: (all) {
          final shown = filterSurahs(all, _query);
          final lastSurah = last == null
              ? null
              : all.where((s) => s.number == last.surah).firstOrNull;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l.searchSurahHint,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              if (lastSurah != null && _query.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Card(
                    color: AppColors.primary,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/quran/${lastSurah.number}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_stories, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.continueReading,
                                    style: t.bodyMedium?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    lastSurah.nameAr,
                                    style: t.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: shown.isEmpty
                    ? Center(child: Text(l.noResults))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: shown.length,
                        itemBuilder: (context, i) =>
                            _SurahTile(surah: shown[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah});
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: scheme.primary.withValues(alpha: 0.12),
            child: Text(
              toArabicDigits('${surah.number}'),
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          title: Text(
            surah.nameAr,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            '${surah.isMakki ? l.makki : l.madani} · ${l.ayahsCount(toArabicDigits('${surah.ayahCount}'))}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 12),
          ),
          onTap: () => context.push('/quran/${surah.number}'),
        ),
      ),
    );
  }
}
