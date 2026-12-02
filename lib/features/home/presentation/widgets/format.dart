import '../../../../l10n/app_localizations.dart';
import '../../../home/data/hijri_format.dart';
import '../../../prayer_times/data/prayer_calc.dart';

String prayerLabel(AppLocalizations l, PrayerName p) => switch (p) {
  PrayerName.fajr => l.fajr,
  PrayerName.dhuhr => l.dhuhr,
  PrayerName.asr => l.asr,
  PrayerName.maghrib => l.maghrib,
  PrayerName.isha => l.isha,
};

String two(int n) => n.toString().padLeft(2, '0');

String formatCountdown(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return toArabicDigits(
    '${two(s ~/ 3600)}:${two((s % 3600) ~/ 60)}:${two(s % 60)}',
  );
}

String formatClock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return toArabicDigits('$h:${two(t.minute)}');
}
