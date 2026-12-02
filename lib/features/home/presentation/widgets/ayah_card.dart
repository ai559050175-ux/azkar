import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/hijri_format.dart';
import '../home_providers.dart';

class AyahCard extends ConsumerWidget {
  const AyahCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.secondary : AppColors.goldText;
    final ayah = ref.watch(dailyAyahProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              l.ayahOfTheDay,
              style: t.bodyMedium?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ayah.when(
              data: (a) => Column(
                children: [
                  Text(
                    '﴿ ${a.text} ﴾',
                    textAlign: TextAlign.center,
                    style: t.titleLarge?.copyWith(
                      fontFamily: AppTheme.quranFontFamily,
                      fontFamilyFallback: const ['Cairo'],
                      height: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.ayahSource(
                      a.surah,
                      toArabicDigits(a.ayahNumber.toString()),
                    ),
                    style: t.bodySmall?.copyWith(fontSize: 12),
                  ),
                ],
              ),
              loading: () => const SizedBox(
                height: 48,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => Text(l.ayahLoadError),
            ),
          ],
        ),
      ),
    );
  }
}
