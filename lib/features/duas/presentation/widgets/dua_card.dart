import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/duas_models.dart';

class DuaCard extends StatelessWidget {
  const DuaCard({super.key, required this.dua});
  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Column(
          children: [
            Text(
              dua.text,
              textAlign: TextAlign.center,
              style: t.titleMedium?.copyWith(height: 2),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    dua.source,
                    style: t.bodySmall?.copyWith(fontSize: 12),
                  ),
                ),
                IconButton(
                  tooltip: l.copy,
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      ClipboardData(text: copyTextFor(dua)),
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
