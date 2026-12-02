import 'dart:math';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../home/data/hijri_format.dart' show toArabicDigits;
import '../../home/presentation/widgets/choose_city_card.dart';
import 'qibla_providers.dart';

const _lightGreen = Color(0xFF2E7D32);
const _darkGreen = Color(0xFF66BB6A);

class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(qiblaStateProvider);

    ref.listen(qiblaStateProvider, (prev, next) {
      final was = prev is QiblaLive && prev.aligned;
      if (next is QiblaLive && next.aligned && !was) {
        HapticFeedback.selectionClick();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l.qibla)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: switch (state) {
              QiblaNeedsLocation() => const ChooseCityCard(),
              QiblaLoading() => const CircularProgressIndicator(),
              QiblaStatic() => _Body(
                bearing: state.bearing,
                heading: 0,
                distanceKm: state.distanceKm,
                label: state.label,
                aligned: false,
                note: l.compassUnavailable,
              ),
              QiblaLive() => _Body(
                bearing: state.bearing,
                heading: state.smoothedHeading,
                distanceKm: state.distanceKm,
                label: state.label,
                aligned: state.aligned,
                note: state.needsCalibration ? l.calibrateHint : null,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.bearing,
    required this.heading,
    required this.distanceKm,
    required this.label,
    required this.aligned,
    this.note,
  });
  final double bearing;
  final double heading;
  final double distanceKm;
  final String label;
  final bool aligned;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final green = isDark ? _darkGreen : _lightGreen;
    final arrowColor = aligned ? green : scheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 300,
          height: 300,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Fixed marker: where the top of the phone points.
              Positioned(
                top: 0,
                child: Icon(Icons.arrow_drop_down, size: 36, color: arrowColor),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: Transform.rotate(
                    angle: -heading * pi / 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: aligned ? green : scheme.outlineVariant,
                              width: aligned ? 6 : 3,
                            ),
                          ),
                        ),
                        for (final e in const [
                          ('شمال', 0.0),
                          ('شرق', 90.0),
                          ('جنوب', 180.0),
                          ('غرب', 270.0),
                        ])
                          Transform.rotate(
                            angle: e.$2 * pi / 180,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Transform.rotate(
                                  angle: -e.$2 * pi / 180,
                                  child: Text(
                                    e.$1,
                                    style: t.titleSmall?.copyWith(
                                      color: e.$2 == 0
                                          ? Colors.red.shade700
                                          : scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Transform.rotate(
                          angle: bearing * pi / 180,
                          child: SizedBox(
                            key: const Key('qibla-arrow'),
                            width: 260,
                            height: 260,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 40),
                                child: Icon(
                                  Icons.navigation_rounded,
                                  size: 96,
                                  color: arrowColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (aligned)
          Text(
            l.facingQibla,
            style: t.titleMedium?.copyWith(
              color: green,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (distanceKm < 1)
          Text(l.atMakkah, style: t.titleMedium)
        else ...[
          Text(
            l.qiblaAngle(toArabicDigits(bearing.round().toString()), label),
            style: t.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            l.distanceToMakkah(toArabicDigits(distanceKm.round().toString())),
            style: t.bodyMedium,
          ),
        ],
        if (note != null) ...[
          const SizedBox(height: 12),
          Text(
            note!,
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: scheme.secondary),
          ),
        ],
      ],
    );
  }
}
