const prayerIds = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

/// The 8 items that count toward the daily ring.
const coreItems = [...prayerIds, 'azkar_morning', 'azkar_evening', 'quran'];

/// All trackable items (fasting is optional and not part of the ring).
const allItems = [...coreItems, 'fasting'];

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

double completionOf(Set<String> done) =>
    coreItems.where(done.contains).length / coreItems.length;

/// Consecutive days (ending today, or yesterday if today is incomplete)
/// on which all five prayers were done.
int streak(Map<String, Set<String>> log, DateTime today) {
  bool full(DateTime d) {
    final s = log[dayKey(d)];
    return s != null && prayerIds.every(s.contains);
  }

  var day = dateOnly(today);
  if (!full(day)) day = day.subtract(const Duration(days: 1));
  var n = 0;
  while (full(day)) {
    n++;
    day = day.subtract(const Duration(days: 1));
  }
  return n;
}
