import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart' show toArabicDigits;
import '../data/tasbeeh_store.dart';
import 'tasbeeh_providers.dart';

class TasbeehScreen extends ConsumerWidget {
  const TasbeehScreen({super.key});

  Future<void> _tap(WidgetRef ref) async {
    final reached = await ref.read(tasbeehProvider.notifier).tap();
    if (reached) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final s = ref.watch(tasbeehProvider);
    final list = ref.watch(tasbeehListProvider).value ?? const [];
    final phrase = list.where((e) => e.id == s.selectedId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tasbeeh),
        actions: [
          IconButton(
            tooltip: l.resetCount,
            icon: const Icon(Icons.restart_alt),
            onPressed: () => ref.read(tasbeehProvider.notifier).reset(),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(ref),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () =>
                        _showPhraseSheet(context, ref, list, s.selectedId),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              phrase?.text ?? '',
                              textAlign: TextAlign.center,
                              style: t.headlineSmall?.copyWith(
                                fontFamily: AppTheme.quranFontFamily,
                                fontFamilyFallback: const ['Cairo'],
                                height: 1.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.expand_more, color: scheme.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: CircularProgressIndicator(
                            value: s.ringProgress,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            color: scheme.primary,
                            backgroundColor: scheme.primary.withValues(
                              alpha: 0.15,
                            ),
                          ),
                        ),
                        Text(
                          toArabicDigits('${s.count}'),
                          style: t.displayLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => _showGoalSheet(context),
                    child: Text(l.goalLabel(toArabicDigits('${s.goal}'))),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.dailyTotalLabel(toArabicDigits('${s.dailyTotal}')),
                    style: t.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showPhraseSheet(
    BuildContext context,
    WidgetRef ref,
    List list,
    String selectedId,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppLocalizations.of(ctx).chooseTasbeeh,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            for (final e in list)
              ListTile(
                selected: e.id == selectedId,
                title: Text(
                  e.text,
                  style: const TextStyle(
                    fontFamily: AppTheme.quranFontFamily,
                    fontFamilyFallback: ['Cairo'],
                    fontSize: 20,
                  ),
                ),
                onTap: () {
                  ref.read(tasbeehProvider.notifier).select(e.id);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showGoalSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _GoalSheet(),
    );
  }
}

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet();

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  final _controller = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final v = int.tryParse(_controller.text.trim());
    if (v == null || v < minGoal || v > maxGoal) {
      setState(() => _invalid = true);
      return;
    }
    ref.read(tasbeehProvider.notifier).setGoal(v);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final goal = ref.watch(tasbeehProvider).goal;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.goalSheetTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final g in const [33, 99, 100])
                ChoiceChip(
                  label: Text(toArabicDigits('$g')),
                  selected: goal == g,
                  onSelected: (_) {
                    ref.read(tasbeehProvider.notifier).setGoal(g);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l.customGoal,
              errorText: _invalid ? l.invalidGoal : null,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}
