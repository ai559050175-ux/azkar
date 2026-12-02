import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../prayer_times/data/prayer_calc.dart';
import 'format.dart';

class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({
    super.key,
    required this.hijri,
    required this.next,
    required this.place,
  });
  final String hijri;
  final NextPrayer next;
  final String place;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(
            '$hijri · $place',
            style: t.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            l.nextPrayerNamed(prayerLabel(l, next.name)),
            style: t.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            formatCountdown(next.remaining),
            textDirection: TextDirection.ltr,
            style: t.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
