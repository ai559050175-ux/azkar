import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/names_models.dart';
import 'names_providers.dart';

class NameDetailScreen extends ConsumerWidget {
  const NameDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final name = ref.watch(nameByIdProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.namesTitle),
        actions: [
          if (name.hasValue)
            IconButton(
              tooltip: l.copy,
              icon: const Icon(Icons.copy_rounded),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final n = name.value!;
                await Clipboard.setData(
                  ClipboardData(text: '${n.nameArabic}\n${n.meaning}'),
                );
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(l.copied),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
        ],
      ),
      body: name.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
        data: (n) => _Body(name: n),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.name});
  final NameOfAllah name;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.secondary : AppColors.goldText;

    Widget evidence(String title, List<Evidence> items, {bool quran = false}) =>
        Card(
          child: ExpansionTile(
            title: Text(title, style: t.titleSmall),
            shape: const Border(),
            collapsedShape: const Border(),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final e in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    children: [
                      Text(
                        e.text,
                        textAlign: TextAlign.center,
                        style: quran
                            ? t.titleMedium?.copyWith(
                                fontFamily: AppTheme.quranFontFamily,
                                fontFamilyFallback: const ['Cairo'],
                                height: 2,
                              )
                            : t.bodyMedium?.copyWith(height: 1.8),
                      ),
                      if (e.source != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          e.source!,
                          textAlign: TextAlign.center,
                          style: t.bodySmall?.copyWith(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SizedBox(height: 8),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name.nameArabic,
              style: t.displayMedium?.copyWith(
                fontFamily: AppTheme.quranFontFamily,
                fontFamilyFallback: const ['Cairo'],
                color: gold,
                height: 1.6,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name.meaning,
          textAlign: TextAlign.center,
          style: t.titleMedium?.copyWith(height: 1.8),
        ),
        const SizedBox(height: 16),
        if (name.explanation.isNotEmpty)
          Card(
            child: ExpansionTile(
              title: Text(l.sectionExplanation, style: t.titleSmall),
              shape: const Border(),
              collapsedShape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Text(
                  name.explanation,
                  style: t.bodyMedium?.copyWith(height: 1.9),
                ),
              ],
            ),
          ),
        if (name.quran.isNotEmpty) ...[
          const SizedBox(height: 8),
          evidence(l.sectionQuranEvidence, name.quran, quran: true),
        ],
        if (name.hadith.isNotEmpty) ...[
          const SizedBox(height: 8),
          evidence(l.sectionHadithEvidence, name.hadith),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextButton.icon(
                onPressed: name.id > 1
                    ? () => context.pushReplacement('/names/${name.id - 1}')
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: Text(l.prevName),
              ),
            ),
            Expanded(
              child: TextButton.icon(
                iconAlignment: IconAlignment.end,
                onPressed: name.id < 99
                    ? () => context.pushReplacement('/names/${name.id + 1}')
                    : null,
                icon: const Icon(Icons.chevron_left),
                label: Text(l.nextName),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
