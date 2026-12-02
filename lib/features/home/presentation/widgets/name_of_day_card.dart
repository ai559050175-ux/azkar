import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../names/presentation/names_providers.dart';

class NameOfDayCard extends ConsumerWidget {
  const NameOfDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.secondary : AppColors.goldText;
    final name = ref.watch(nameOfDayProvider).value;
    if (name == null) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/names/${name.id}'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                l.nameOfDay,
                style: t.bodyMedium?.copyWith(
                  color: gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name.nameArabic,
                style: t.headlineMedium?.copyWith(
                  fontFamily: AppTheme.quranFontFamily,
                  fontFamilyFallback: const ['Cairo'],
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name.meaning,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
