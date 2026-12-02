import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../prayer_times/presentation/prayer_providers.dart';
import 'home_providers.dart';
import 'widgets/ayah_card.dart';
import 'widgets/choose_city_card.dart';
import 'widgets/name_of_day_card.dart';
import 'widgets/next_prayer_card.dart';
import 'widgets/prayer_strip.dart';
import 'widgets/shortcuts_grid.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final prayer = ref.watch(prayerStateProvider);
    final hijri = ref.watch(hijriTextProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          IconButton(
            tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .set(isDark ? ThemeMode.light : ThemeMode.dark),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          switch (prayer) {
            PrayerNeedsLocation() => const ChooseCityCard(),
            PrayerReady(:final today, :final next, :final location) => Column(
              children: [
                NextPrayerCard(hijri: hijri, next: next, place: location.label),
                const SizedBox(height: 12),
                PrayerStrip(today: today, next: next.name),
              ],
            ),
          },
          const SizedBox(height: 12),
          const AyahCard(),
          const SizedBox(height: 12),
          const NameOfDayCard(),
          const SizedBox(height: 12),
          const ShortcutsGrid(),
        ],
      ),
    );
  }
}
