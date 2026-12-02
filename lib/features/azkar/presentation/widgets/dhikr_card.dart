import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/data/hijri_format.dart' show toArabicDigits;
import '../../data/azkar_models.dart';

class DhikrCard extends StatefulWidget {
  const DhikrCard({
    super.key,
    required this.dhikr,
    required this.remaining,
    required this.onTap,
  });
  final Dhikr dhikr;
  final int remaining;
  final VoidCallback onTap;

  @override
  State<DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<DhikrCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final done = widget.remaining == 0;
    final d = widget.dhikr;
    final hasExtra = d.virtue.isNotEmpty || d.source.isNotEmpty;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: done ? 0.6 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: done ? null : widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  d.text,
                  textAlign: TextAlign.center,
                  style: t.titleMedium?.copyWith(height: 2),
                ),
                const SizedBox(height: 12),
                if (done)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: scheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        l.completed,
                        style: t.titleSmall?.copyWith(color: scheme.primary),
                      ),
                    ],
                  )
                else
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.primary, width: 4),
                    ),
                    child: Text(
                      toArabicDigits('${widget.remaining}'),
                      style: t.titleLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (hasExtra) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      l.virtueAndSource,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.secondary
                            : AppColors.goldText,
                      ),
                    ),
                  ),
                  if (_expanded) ...[
                    if (d.virtue.isNotEmpty)
                      Text(
                        d.virtue,
                        textAlign: TextAlign.center,
                        style: t.bodyMedium,
                      ),
                    if (d.virtue.isNotEmpty && d.source.isNotEmpty)
                      const SizedBox(height: 8),
                    if (d.source.isNotEmpty)
                      Text(
                        d.source,
                        textAlign: TextAlign.center,
                        style: t.bodySmall?.copyWith(fontSize: 12),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
