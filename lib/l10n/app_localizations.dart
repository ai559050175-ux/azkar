import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'أذكار'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @azkar.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get azkar;

  /// No description provided for @duas.
  ///
  /// In ar, this message translates to:
  /// **'الأدعية'**
  String get duas;

  /// No description provided for @quran.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get quran;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get more;

  /// No description provided for @worship.
  ///
  /// In ar, this message translates to:
  /// **'العبادات'**
  String get worship;

  /// No description provided for @qibla.
  ///
  /// In ar, this message translates to:
  /// **'القبلة'**
  String get qibla;

  /// No description provided for @fajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get fajr;

  /// No description provided for @dhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get isha;

  /// No description provided for @nextPrayer.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة'**
  String get nextPrayer;

  /// No description provided for @nextPrayerNamed.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة: {name}'**
  String nextPrayerNamed(String name);

  /// No description provided for @ayahOfTheDay.
  ///
  /// In ar, this message translates to:
  /// **'آية اليوم'**
  String get ayahOfTheDay;

  /// No description provided for @ayahSource.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · الآية {number}'**
  String ayahSource(String surah, String number);

  /// No description provided for @chooseCity.
  ///
  /// In ar, this message translates to:
  /// **'حدّد مدينتك'**
  String get chooseCity;

  /// No description provided for @chooseCityHint.
  ///
  /// In ar, this message translates to:
  /// **'لنعرض مواقيت الصلاة، اسمح بالوصول إلى موقعك أو اختر مدينتك يدوياً.'**
  String get chooseCityHint;

  /// No description provided for @useMyLocation.
  ///
  /// In ar, this message translates to:
  /// **'استخدم موقعي'**
  String get useMyLocation;

  /// No description provided for @pickCityManually.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدينة'**
  String get pickCityManually;

  /// No description provided for @locationWhyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لماذا نحتاج موقعك؟'**
  String get locationWhyTitle;

  /// No description provided for @locationWhyBody.
  ///
  /// In ar, this message translates to:
  /// **'نستخدم موقعك على جهازك فقط لحساب مواقيت الصلاة بدقة، ولا يُرسل إلى أي جهة.'**
  String get locationWhyBody;

  /// No description provided for @continueLabel.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueLabel;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @ayahLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل آية اليوم'**
  String get ayahLoadError;

  /// No description provided for @progressOf.
  ///
  /// In ar, this message translates to:
  /// **'{done} / {total}'**
  String progressOf(String done, String total);

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get completed;

  /// No description provided for @tapToCount.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للعدّ'**
  String get tapToCount;

  /// No description provided for @virtueAndSource.
  ///
  /// In ar, this message translates to:
  /// **'الفضل والمصدر'**
  String get virtueAndSource;

  /// No description provided for @restart.
  ///
  /// In ar, this message translates to:
  /// **'إعادة البدء'**
  String get restart;

  /// No description provided for @loadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحميل'**
  String get loadError;

  /// No description provided for @remainingTimes.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي: {n}'**
  String remainingTimes(String n);

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get copied;

  /// No description provided for @soon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get soon;

  /// No description provided for @searchSurahHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم السورة'**
  String get searchSurahHint;

  /// No description provided for @makki.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get makki;

  /// No description provided for @madani.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get madani;

  /// No description provided for @ayahsCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} آية'**
  String ayahsCount(String n);

  /// No description provided for @continueReading.
  ///
  /// In ar, this message translates to:
  /// **'متابعة القراءة'**
  String get continueReading;

  /// No description provided for @bookmarksTitle.
  ///
  /// In ar, this message translates to:
  /// **'العلامات المرجعية'**
  String get bookmarksTitle;

  /// No description provided for @noBookmarks.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد علامات مرجعية بعد'**
  String get noBookmarks;

  /// No description provided for @surahAyah.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} · الآية {n}'**
  String surahAyah(String surah, String n);

  /// No description provided for @bookmarkAdd.
  ///
  /// In ar, this message translates to:
  /// **'علامة مرجعية'**
  String get bookmarkAdd;

  /// No description provided for @bookmarkRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة العلامة'**
  String get bookmarkRemove;

  /// No description provided for @copyAyah.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الآية'**
  String get copyAyah;

  /// No description provided for @fontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get fontSize;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResults;

  /// No description provided for @tasbeeh.
  ///
  /// In ar, this message translates to:
  /// **'التسابيح'**
  String get tasbeeh;

  /// No description provided for @dailyTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي اليوم: {n}'**
  String dailyTotalLabel(String n);

  /// No description provided for @goalLabel.
  ///
  /// In ar, this message translates to:
  /// **'الهدف: {n}'**
  String goalLabel(String n);

  /// No description provided for @customGoal.
  ///
  /// In ar, this message translates to:
  /// **'رقم آخر'**
  String get customGoal;

  /// No description provided for @resetCount.
  ///
  /// In ar, this message translates to:
  /// **'تصفير'**
  String get resetCount;

  /// No description provided for @chooseTasbeeh.
  ///
  /// In ar, this message translates to:
  /// **'اختر التسبيحة'**
  String get chooseTasbeeh;

  /// No description provided for @invalidGoal.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقماً بين ١ و١٠٠٠٠'**
  String get invalidGoal;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @goalSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get goalSheetTitle;

  /// No description provided for @qiblaAngle.
  ///
  /// In ar, this message translates to:
  /// **'زاوية القبلة: {deg}° ({dir})'**
  String qiblaAngle(String deg, String dir);

  /// No description provided for @distanceToMakkah.
  ///
  /// In ar, this message translates to:
  /// **'المسافة إلى مكة: {km} كم'**
  String distanceToMakkah(String km);

  /// No description provided for @compassUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'البوصلة غير متاحة على هذا الجهاز'**
  String get compassUnavailable;

  /// No description provided for @calibrateHint.
  ///
  /// In ar, this message translates to:
  /// **'حرّك الهاتف على شكل ٨ لمعايرة البوصلة'**
  String get calibrateHint;

  /// No description provided for @facingQibla.
  ///
  /// In ar, this message translates to:
  /// **'القبلة أمامك'**
  String get facingQibla;

  /// No description provided for @turnToQibla.
  ///
  /// In ar, this message translates to:
  /// **'أدر الهاتف نحو السهم'**
  String get turnToQibla;

  /// No description provided for @atMakkah.
  ///
  /// In ar, this message translates to:
  /// **'أنت في مكة المكرمة'**
  String get atMakkah;

  /// No description provided for @sectionPrayers.
  ///
  /// In ar, this message translates to:
  /// **'الصلوات'**
  String get sectionPrayers;

  /// No description provided for @sectionAzkar.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get sectionAzkar;

  /// No description provided for @sectionQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن'**
  String get sectionQuran;

  /// No description provided for @sectionFasting.
  ///
  /// In ar, this message translates to:
  /// **'الصيام'**
  String get sectionFasting;

  /// No description provided for @itemAzkarMorning.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح'**
  String get itemAzkarMorning;

  /// No description provided for @itemAzkarEvening.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المساء'**
  String get itemAzkarEvening;

  /// No description provided for @itemQuran.
  ///
  /// In ar, this message translates to:
  /// **'ورد القرآن'**
  String get itemQuran;

  /// No description provided for @itemFasting.
  ///
  /// In ar, this message translates to:
  /// **'صيام اليوم (اختياري)'**
  String get itemFasting;

  /// No description provided for @streakLabel.
  ///
  /// In ar, this message translates to:
  /// **'متتالية الصلوات: {n} يوم'**
  String streakLabel(String n);

  /// No description provided for @todayLabel.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayLabel;

  /// No description provided for @dayMon.
  ///
  /// In ar, this message translates to:
  /// **'الإثنين'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get daySun;

  /// No description provided for @namesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسماء الله الحسنى'**
  String get namesTitle;

  /// No description provided for @searchNameHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن اسم'**
  String get searchNameHint;

  /// No description provided for @nameOfDay.
  ///
  /// In ar, this message translates to:
  /// **'اسم اليوم'**
  String get nameOfDay;

  /// No description provided for @sectionExplanation.
  ///
  /// In ar, this message translates to:
  /// **'الشرح'**
  String get sectionExplanation;

  /// No description provided for @sectionQuranEvidence.
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get sectionQuranEvidence;

  /// No description provided for @sectionHadithEvidence.
  ///
  /// In ar, this message translates to:
  /// **'الأحاديث'**
  String get sectionHadithEvidence;

  /// No description provided for @prevName.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get prevName;

  /// No description provided for @nextName.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get nextName;

  /// No description provided for @ruqyahTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرقية الشرعية'**
  String get ruqyahTitle;

  /// No description provided for @ruqyahNote.
  ///
  /// In ar, this message translates to:
  /// **'الرقية الشرعية لا تغني عن مراجعة الطبيب عند المرض.'**
  String get ruqyahNote;

  /// No description provided for @currentLocation.
  ///
  /// In ar, this message translates to:
  /// **'موقعك الحالي'**
  String get currentLocation;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
