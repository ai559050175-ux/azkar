import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart';
import '../data/worship_items.dart';
import 'worship_providers.dart';

String _label(AppLocalizations l, String id) => switch (id) {
  'fajr' => l.fajr,
  'dhuhr' => l.dhuhr,
  'asr' => l.asr,
  'maghrib' => l.maghrib,
  'isha' => l.isha,
  'azkar_morning' => l.itemAzkarMorning,
  'azkar_evening' => l.itemAzkarEvening,
  'quran' => l.itemQuran,
  'fasting' => l.itemFasting,
  _ => id,
};

String _weekday(AppLocalizations l, DateTime d) => switch (d.weekday) {
  DateTime.monday => l.dayMon,
  DateTime.tuesday => l.dayTue,
  DateTime.wednesday => l.dayWed,
  DateTime.thursday => l.dayThu,
  DateTime.friday => l.dayFri,
  DateTime.saturday => l.daySat,
  _ => l.daySun,
};

class WorshipScreen extends ConsumerWidget {
  const WorshipScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final s = ref.watch(worshipProvider);
    final notifier = ref.read(worshipProvider.notifier);
    final done = s.selectedDone;
    final coreDone = coreItems.where(done.contains).length;
    final isToday = dateOnly(s.selected) == s.today;

    Widget section(String title, List<String> ids) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(
            title,
            style: t.titleSmall?.copyWith(color: scheme.primary),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final id in ids)
                CheckboxListTile(
                  value: done.contains(id),
                  onChanged: (_) => notifier.toggle(id),
                  title: Text(_label(l, id)),
                ),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.worship)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: CircularProgressIndicator(
                            value: s.selectedCompletion,
                            strokeWidth: 9,
                            strokeCap: StrokeCap.round,
                            color: scheme.primary,
                            backgroundColor: scheme.primary.withValues(
                              alpha: 0.15,
                            ),
                          ),
                        ),
                        Text(
                          l.progressOf(
                            toArabicDigits('$coreDone'),
                            toArabicDigits('${coreItems.length}'),
                          ),
                          style: t.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isToday
                              ? '${l.todayLabel} · ${formatHijri(s.selected)}'
                              : formatHijri(s.selected),
                          style: t.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.streakLabel(toArabicDigits('${s.streakDays}')),
                          style: t.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in s.weekDays)
                Expanded(
                  child: InkWell(
                    key: Key('day-${dayKey(d)}'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => notifier.select(d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: dateOnly(d) == dateOnly(s.selected)
                            ? Border.all(color: scheme.primary, width: 2)
                            : null,
                      ),
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _weekday(l, d),
                              style: t.bodySmall?.copyWith(fontSize: 11),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    value: s.completionFor(d),
                                    strokeWidth: 3,
                                    color: scheme.primary,
                                    backgroundColor: scheme.primary.withValues(
                                      alpha: 0.15,
                                    ),
                                  ),
                                ),
                                Text(
                                  toArabicDigits('${d.day}'),
                                  style: t.bodySmall?.copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          section(l.sectionPrayers, prayerIds),
          section(l.sectionAzkar, const ['azkar_morning', 'azkar_evening']),
          section(l.sectionQuran, const ['quran']),
          section(l.sectionFasting, const ['fasting']),
        ],
      ),
    );
  }
}
