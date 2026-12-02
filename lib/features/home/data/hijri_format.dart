import 'package:hijri/hijri_calendar.dart';

const _months = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

String toArabicDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  return input.replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => arabic[int.parse(m.group(0)!)],
  );
}

/// e.g. `٢٥ جمادى الأولى ١٤٤٨ هـ`. [adjustDays] shifts the civil date first.
String formatHijri(DateTime date, {int adjustDays = 0}) {
  final d = HijriCalendar.fromDate(date.add(Duration(days: adjustDays)));
  return toArabicDigits('${d.hDay} ${_months[d.hMonth - 1]} ${d.hYear} هـ');
}
