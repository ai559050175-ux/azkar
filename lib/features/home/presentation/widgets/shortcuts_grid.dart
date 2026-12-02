import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

class ShortcutsGrid extends StatelessWidget {
  const ShortcutsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (l.quran, Icons.menu_book_rounded, '/quran'),
      (l.azkar, Icons.wb_sunny_rounded, '/azkar'),
      (l.duas, Icons.volunteer_activism_rounded, '/duas'),
      (l.tasbeeh, Icons.radio_button_checked_rounded, '/tasbeeh'),
      (l.worship, Icons.checklist_rounded, '/worship'),
      (l.qibla, Icons.explore_rounded, '/qibla'),
      (l.namesTitle, Icons.auto_awesome_rounded, '/names'),
      (l.ruqyahTitle, Icons.shield_rounded, '/ruqyah'),
    ];
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final height = 64.0 * scale;

    Widget tile((String, IconData, String) item) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(item.$3),
        child: SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.$2, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: tile(items[i])),
              if (i + 1 < items.length) ...[
                const SizedBox(width: 12),
                Expanded(child: tile(items[i + 1])),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
