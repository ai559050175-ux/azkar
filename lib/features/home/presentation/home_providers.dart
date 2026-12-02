import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../data/daily_ayah.dart';
import '../data/hijri_format.dart';

final hijriTextProvider = Provider<String>((ref) {
  final now = ref.watch(clockProvider).value ?? DateTime.now();
  return formatHijri(now);
});

final dailyAyahProvider = FutureProvider<DailyAyah>((ref) async {
  final list = await loadDailyAyahs(rootBundle);
  return ayahForDate(list, DateTime.now());
});
