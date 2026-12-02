// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'أذكار';

  @override
  String get home => 'الرئيسية';

  @override
  String get azkar => 'الأذكار';

  @override
  String get duas => 'الأدعية';

  @override
  String get quran => 'المصحف';

  @override
  String get more => 'المزيد';

  @override
  String get worship => 'العبادات';

  @override
  String get qibla => 'القبلة';

  @override
  String get fajr => 'الفجر';

  @override
  String get dhuhr => 'الظهر';

  @override
  String get asr => 'العصر';

  @override
  String get maghrib => 'المغرب';

  @override
  String get isha => 'العشاء';

  @override
  String get nextPrayer => 'الصلاة القادمة';

  @override
  String nextPrayerNamed(String name) {
    return 'الصلاة القادمة: $name';
  }

  @override
  String get ayahOfTheDay => 'آية اليوم';

  @override
  String ayahSource(String surah, String number) {
    return '$surah · الآية $number';
  }

  @override
  String get chooseCity => 'حدّد مدينتك';

  @override
  String get chooseCityHint =>
      'لنعرض مواقيت الصلاة، اسمح بالوصول إلى موقعك أو اختر مدينتك يدوياً.';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get pickCityManually => 'اختر مدينة';

  @override
  String get locationWhyTitle => 'لماذا نحتاج موقعك؟';

  @override
  String get locationWhyBody =>
      'نستخدم موقعك على جهازك فقط لحساب مواقيت الصلاة بدقة، ولا يُرسل إلى أي جهة.';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get ayahLoadError => 'تعذّر تحميل آية اليوم';

  @override
  String progressOf(String done, String total) {
    return '$done / $total';
  }

  @override
  String get completed => 'مكتمل';

  @override
  String get tapToCount => 'اضغط للعدّ';

  @override
  String get virtueAndSource => 'الفضل والمصدر';

  @override
  String get restart => 'إعادة البدء';

  @override
  String get loadError => 'تعذّر التحميل';

  @override
  String remainingTimes(String n) {
    return 'المتبقي: $n';
  }

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get soon => 'قريباً';

  @override
  String get searchSurahHint => 'ابحث باسم السورة';

  @override
  String get makki => 'مكية';

  @override
  String get madani => 'مدنية';

  @override
  String ayahsCount(String n) {
    return '$n آية';
  }

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String get bookmarksTitle => 'العلامات المرجعية';

  @override
  String get noBookmarks => 'لا توجد علامات مرجعية بعد';

  @override
  String surahAyah(String surah, String n) {
    return 'سورة $surah · الآية $n';
  }

  @override
  String get bookmarkAdd => 'علامة مرجعية';

  @override
  String get bookmarkRemove => 'إزالة العلامة';

  @override
  String get copyAyah => 'نسخ الآية';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get tasbeeh => 'التسابيح';

  @override
  String dailyTotalLabel(String n) {
    return 'إجمالي اليوم: $n';
  }

  @override
  String goalLabel(String n) {
    return 'الهدف: $n';
  }

  @override
  String get customGoal => 'رقم آخر';

  @override
  String get resetCount => 'تصفير';

  @override
  String get chooseTasbeeh => 'اختر التسبيحة';

  @override
  String get invalidGoal => 'أدخل رقماً بين ١ و١٠٠٠٠';

  @override
  String get save => 'حفظ';

  @override
  String get goalSheetTitle => 'الهدف';

  @override
  String qiblaAngle(String deg, String dir) {
    return 'زاوية القبلة: $deg° ($dir)';
  }

  @override
  String distanceToMakkah(String km) {
    return 'المسافة إلى مكة: $km كم';
  }

  @override
  String get compassUnavailable => 'البوصلة غير متاحة على هذا الجهاز';

  @override
  String get calibrateHint => 'حرّك الهاتف على شكل ٨ لمعايرة البوصلة';

  @override
  String get facingQibla => 'القبلة أمامك';

  @override
  String get turnToQibla => 'أدر الهاتف نحو السهم';

  @override
  String get atMakkah => 'أنت في مكة المكرمة';

  @override
  String get sectionPrayers => 'الصلوات';

  @override
  String get sectionAzkar => 'الأذكار';

  @override
  String get sectionQuran => 'القرآن';

  @override
  String get sectionFasting => 'الصيام';

  @override
  String get itemAzkarMorning => 'أذكار الصباح';

  @override
  String get itemAzkarEvening => 'أذكار المساء';

  @override
  String get itemQuran => 'ورد القرآن';

  @override
  String get itemFasting => 'صيام اليوم (اختياري)';

  @override
  String streakLabel(String n) {
    return 'متتالية الصلوات: $n يوم';
  }

  @override
  String get todayLabel => 'اليوم';

  @override
  String get dayMon => 'الإثنين';

  @override
  String get dayTue => 'الثلاثاء';

  @override
  String get dayWed => 'الأربعاء';

  @override
  String get dayThu => 'الخميس';

  @override
  String get dayFri => 'الجمعة';

  @override
  String get daySat => 'السبت';

  @override
  String get daySun => 'الأحد';

  @override
  String get namesTitle => 'أسماء الله الحسنى';

  @override
  String get searchNameHint => 'ابحث عن اسم';

  @override
  String get nameOfDay => 'اسم اليوم';

  @override
  String get sectionExplanation => 'الشرح';

  @override
  String get sectionQuranEvidence => 'الآيات';

  @override
  String get sectionHadithEvidence => 'الأحاديث';

  @override
  String get prevName => 'السابق';

  @override
  String get nextName => 'التالي';

  @override
  String get ruqyahTitle => 'الرقية الشرعية';

  @override
  String get ruqyahNote => 'الرقية الشرعية لا تغني عن مراجعة الطبيب عند المرض.';

  @override
  String get currentLocation => 'موقعك الحالي';
}
