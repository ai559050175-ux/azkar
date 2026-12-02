import 'package:azkar/features/prayer_times/presentation/prayer_providers.dart';
import 'package:azkar/features/quran/data/quran_models.dart';
import 'package:azkar/features/quran/presentation/quran_providers.dart';
import 'package:azkar/features/quran/presentation/quran_reader_screen.dart';
import 'package:azkar/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _surahs = [
  Surah(number: 1, nameAr: 'الفاتحة', ayahCount: 2, isMakki: true),
  Surah(number: 2, nameAr: 'البقرة', ayahCount: 3, isMakki: false),
  Surah(number: 9, nameAr: 'التوبة', ayahCount: 2, isMakki: false),
];

List<Ayah> _ayahsOf(int s) => switch (s) {
  1 => const [Ayah(n: 1, text: 'BISM'), Ayah(n: 2, text: 'HAMD')],
  2 => const [
    Ayah(n: 1, text: 'ALIF'),
    Ayah(n: 2, text: 'DHALIK'),
    Ayah(n: 3, text: 'ALLADHINA'),
  ],
  9 => const [Ayah(n: 1, text: 'BARAA'), Ayah(n: 2, text: 'ILLA')],
  _ => throw StateError('unknown'),
};

Future<void> _pump(
  WidgetTester tester,
  int surah, {
  double scale = 1,
  int? ayah,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        surahsProvider.overrideWith((ref) async => _surahs),
        ayahsProvider.overrideWith((ref, s) async => _ayahsOf(s)),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: QuranReaderScreen(surah: surah, initialAyah: ayah),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

Offset _ayahPoint(WidgetTester t, String sub) {
  final f = find.byWidgetPredicate(
    (w) => w is RichText && w.text.toPlainText().contains(sub),
  );
  final rp = t.renderObject<RenderParagraph>(f.first);
  final i = rp.text.toPlainText().indexOf(sub);
  final box = rp
      .getBoxesForSelection(
        TextSelection(baseOffset: i, extentOffset: i + sub.length),
      )
      .first;
  return rp.localToGlobal(box.toRect().center);
}

ProviderContainer _c(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(QuranReaderScreen)));

void main() {
  testWidgets('bismillah header: surah 2 yes, surah 1 and 9 no', (
    tester,
  ) async {
    await _pump(tester, 2);
    expect(find.text('BISM'), findsOneWidget);
    await _pump(tester, 1);
    expect(find.text('BISM'), findsNothing);
    await _pump(tester, 9);
    expect(find.text('BISM'), findsNothing);
  });

  testWidgets('ayah markers use Arabic digits', (tester) async {
    await _pump(tester, 2);
    expect(find.textContaining('﴿١﴾', findRichText: true), findsOneWidget);
    expect(find.textContaining('﴿٣﴾', findRichText: true), findsOneWidget);
  });

  testWidgets('long press targets the right ayah and bookmarks it', (
    tester,
  ) async {
    await _pump(tester, 2);
    await tester.longPressAt(_ayahPoint(tester, 'DHALIK'));
    await tester.pumpAndSettle();
    expect(find.text('علامة مرجعية'), findsOneWidget);
    await tester.tap(find.text('علامة مرجعية'));
    await tester.pumpAndSettle();
    expect(_c(tester).read(bookmarksProvider), {'2:2'});
  });

  testWidgets('copy writes text and source to clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, 2);
    await tester.longPressAt(_ayahPoint(tester, 'ALLADHINA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نسخ الآية'));
    await tester.pumpAndSettle();
    expect(copied, 'ALLADHINA\nسورة البقرة · الآية ٣');
  });

  testWidgets('font size slider changes and persists', (tester) async {
    await _pump(tester, 2);
    await tester.tap(find.byTooltip('حجم الخط'));
    await tester.pumpAndSettle();
    final before = _c(tester).read(fontSizeProvider);
    await tester.drag(find.byType(Slider), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(_c(tester).read(fontSizeProvider), isNot(before));
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getDouble('mushaf_font_size'),
      _c(tester).read(fontSizeProvider),
    );
  });

  testWidgets('unknown surah shows load error', (tester) async {
    await _pump(tester, 0);
    expect(find.text('تعذّر التحميل'), findsOneWidget);
  });

  testWidgets('no overflow at 1.5x', (tester) async {
    await _pump(tester, 2, scale: 1.5);
    expect(tester.takeException(), isNull);
  });
}
