import 'package:flutter/gestures.dart' show LongPressGestureRecognizer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart' show toArabicDigits;
import '../data/mushaf_store.dart';
import '../data/quran_models.dart';
import 'quran_providers.dart';
import 'widgets/ayah_sheet.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({super.key, required this.surah, this.initialAyah});
  final int surah;
  final int? initialAyah;

  @override
  ConsumerState<QuranReaderScreen> createState() => _State();
}

class _State extends ConsumerState<QuranReaderScreen> {
  final _controller = ScrollController();
  final _recognizers = <LongPressGestureRecognizer>[];
  bool _restored = false;

  @override
  void dispose() {
    _controller.dispose();
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  void _restore(List<Ayah> ayahs) {
    if (_restored) return;
    _restored = true;
    double? fraction;
    final target = widget.initialAyah;
    if (target != null) {
      final total = ayahs.fold<int>(0, (a, e) => a + e.text.length);
      final before = ayahs
          .where((e) => e.n < target)
          .fold<int>(0, (a, e) => a + e.text.length);
      fraction = total == 0 ? 0 : before / total;
    } else {
      final last = ref.read(lastReadProvider);
      if (last != null && last.surah == widget.surah) fraction = last.fraction;
    }
    if (fraction == null) return;
    final f = fraction;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final max = _controller.position.maxScrollExtent;
      if (max > 0) _controller.jumpTo((f * max).clamp(0.0, max));
    });
  }

  void _saveLastRead() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    final f = max <= 0 ? 0.0 : _controller.offset / max;
    ref
        .read(lastReadProvider.notifier)
        .set(LastRead(surah: widget.surah, fraction: f));
  }

  void _showAyahSheet(Ayah a, String surahName) {
    final l = AppLocalizations.of(context);
    final marked = ref
        .read(bookmarksProvider)
        .contains('${widget.surah}:${a.n}');
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => AyahSheet(
        bookmarked: marked,
        onToggleBookmark: () =>
            ref.read(bookmarksProvider.notifier).toggle(widget.surah, a.n),
        copyText:
            '${a.text}\n${l.surahAyah(surahName, toArabicDigits('${a.n}'))}',
      ),
    );
  }

  void _showFontSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final size = ref.watch(fontSizeProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).fontSize,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    min: minFontSize,
                    max: maxFontSize,
                    value: size,
                    onChanged: (v) =>
                        ref.read(fontSizeProvider.notifier).set(v),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ayahsAsync = ref.watch(ayahsProvider(widget.surah));
    final surahName =
        ref
            .watch(surahsProvider)
            .value
            ?.where((s) => s.number == widget.surah)
            .firstOrNull
            ?.nameAr ??
        l.quran;
    final fontSize = ref.watch(fontSizeProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final bismillah = ref.watch(ayahsProvider(1)).value?.first.text;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final markerColor = isDark ? AppColors.secondary : AppColors.goldText;
    final scheme = Theme.of(context).colorScheme;
    final showBismillah = widget.surah != 1 && widget.surah != 9;

    return Scaffold(
      appBar: AppBar(
        title: Text(surahName),
        actions: [
          IconButton(
            tooltip: l.fontSize,
            icon: const Icon(Icons.text_fields),
            onPressed: _showFontSheet,
          ),
        ],
      ),
      body: ayahsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l.loadError)),
        data: (ayahs) {
          _restore(ayahs);
          for (final r in _recognizers) {
            r.dispose();
          }
          _recognizers.clear();
          final base = TextStyle(
            fontFamily: AppTheme.quranFontFamily,
            fontFamilyFallback: const ['Cairo'],
            fontSize: fontSize,
            height: 2.2,
            color: scheme.onSurface,
          );
          final spans = <InlineSpan>[];
          for (final a in ayahs) {
            final r = LongPressGestureRecognizer()
              ..onLongPress = () => _showAyahSheet(a, surahName);
            _recognizers.add(r);
            final marked = bookmarks.contains('${widget.surah}:${a.n}');
            spans.add(TextSpan(text: '${a.text} ', recognizer: r));
            spans.add(
              TextSpan(
                text: '﴿${toArabicDigits('${a.n}')}﴾ ',
                style: TextStyle(
                  color: marked ? scheme.primary : markerColor,
                  fontWeight: marked ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            );
          }
          return NotificationListener<ScrollEndNotification>(
            onNotification: (_) {
              _saveLastRead();
              return false;
            },
            child: SingleChildScrollView(
              controller: _controller,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                children: [
                  if (showBismillah && bismillah != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        bismillah,
                        textAlign: TextAlign.center,
                        style: base.copyWith(
                          fontSize: fontSize + 2,
                          color: markerColor,
                        ),
                      ),
                    ),
                  Text.rich(
                    TextSpan(style: base, children: spans),
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
