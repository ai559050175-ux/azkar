import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../prayer_times/data/prayer_calc.dart';
import 'format.dart';

class PrayerStrip extends StatelessWidget {
  const PrayerStrip({super.key, required this.today, required this.next});
  final PrayerDay today;
  final PrayerName next;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          children: [
            for (final p in PrayerName.values)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: p == next
                        ? scheme.primary.withValues(alpha: 0.15)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        prayerLabel(l, p),
                        style: t.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: p == next
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: p == next ? scheme.primary : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatClock(today.times[p]!),
                        style: t.bodySmall?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
