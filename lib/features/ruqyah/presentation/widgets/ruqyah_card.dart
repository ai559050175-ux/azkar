import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/ruqyah_models.dart';

class RuqyahCard extends StatelessWidget {
  const RuqyahCard({super.key, required this.item, this.quranText = false});
  final RuqyahItem item;

  /// Quran items use the Quranic font; hadith use the regular UI font.
  final bool quranText;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          children: [
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: t.titleSmall?.copyWith(color: scheme.primary),
            ),
            const SizedBox(height: 12),
            Text(
              item.text,
              textAlign: TextAlign.center,
              style: quranText
                  ? t.titleMedium?.copyWith(
                      fontFamily: AppTheme.quranFontFamily,
                      fontFamilyFallback: const ['Cairo'],
                      height: 2,
                    )
                  : t.bodyLarge?.copyWith(height: 1.9),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.source,
                    style: t.bodySmall?.copyWith(fontSize: 12),
                  ),
                ),
                IconButton(
                  tooltip: l.copy,
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      ClipboardData(text: copyTextFor(item)),
                    );
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l.copied),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
