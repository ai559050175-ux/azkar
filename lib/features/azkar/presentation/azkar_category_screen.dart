import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart' show toArabicDigits;
import '../data/azkar_models.dart';
import '../../worship/presentation/worship_providers.dart';
import 'azkar_providers.dart';
import 'widgets/dhikr_card.dart';

class AzkarCategoryScreen extends ConsumerStatefulWidget {
  const AzkarCategoryScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  ConsumerState<AzkarCategoryScreen> createState() => _State();
}

class _State extends ConsumerState<AzkarCategoryScreen> {
  List<GlobalKey> _keys = [];
  bool _userScrolling = false;

  Future<void> _onTap(List<Dhikr> list, int index) async {
    final notifier = ref.read(
      azkarProgressProvider(widget.categoryId).notifier,
    );
    final d = list[index];
    await notifier.tap(d);
    final progress = ref.read(azkarProgressProvider(widget.categoryId));
    if (progress.isDone(d)) {
      HapticFeedback.mediumImpact();
      if (progress.doneCount(list) == list.length) {
        ref.read(worshipProvider.notifier).markAzkarDone(widget.categoryId);
      }
      final next = progress.nextIncompleteIndex(list, after: index);
      if (next != null && next != index) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (!mounted || _userScrolling) return;
        final ctx = _keys[next].currentContext;
        if (ctx != null && ctx.mounted) {
          await Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            alignment: 0.1,
          );
        }
      }
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(dhikrListProvider(widget.categoryId));
    final cats = ref.watch(categoriesProvider).value;
    final title =
        cats?.where((c) => c.id == widget.categoryId).firstOrNull?.title ??
        l.azkar;
    final progress = ref.watch(azkarProgressProvider(widget.categoryId));

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: l.restart,
            icon: const Icon(Icons.restart_alt),
            onPressed: () => ref
                .read(azkarProgressProvider(widget.categoryId).notifier)
                .reset(),
          ),
        ],
      ),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
        data: (items) {
          if (_keys.length != items.length) {
            _keys = List.generate(items.length, (_) => GlobalKey());
          }
          final done = progress.doneCount(items);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        l.progressOf(
                          toArabicDigits('$done'),
                          toArabicDigits('${items.length}'),
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: items.isEmpty ? 0 : done / items.length,
                        minHeight: 6,
                        color: AppColors.primary,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n is ScrollStartNotification && n.dragDetails != null) {
                      _userScrolling = true;
                    } else if (n is ScrollEndNotification) {
                      _userScrolling = false;
                    }
                    return false;
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => KeyedSubtree(
                      key: _keys[i],
                      child: DhikrCard(
                        dhikr: items[i],
                        remaining: progress.remainingFor(items[i]),
                        onTap: () => _onTap(items, i),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
