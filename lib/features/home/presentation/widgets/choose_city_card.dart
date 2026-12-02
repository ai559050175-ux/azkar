import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../prayer_times/data/cities.dart';
import '../../../prayer_times/data/location_repository.dart';
import '../../../prayer_times/presentation/prayer_providers.dart';

class ChooseCityCard extends ConsumerWidget {
  const ChooseCityCard({super.key});

  Future<void> _useLocation(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.locationWhyTitle),
        content: Text(l.locationWhyBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.continueLabel),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(locationRepositoryProvider);
    var status = await repo.status();
    if (status == LocationStatus.needsPermission) {
      status = await repo.requestPermission();
    }
    final pos = status == LocationStatus.ready ? await repo.detect() : null;
    if (pos != null) {
      final cities = await ref.read(citiesProvider.future);
      await ref
          .read(savedLocationProvider.notifier)
          .set(
            SavedLocation(
              lat: pos.lat,
              lng: pos.lng,
              label: l.currentLocation,
              countryCode: countryForCoordinates(pos.lat, pos.lng, cities),
            ),
          );
    } else if (context.mounted) {
      await _pickCity(context, ref);
    }
  }

  Future<void> _pickCity(BuildContext context, WidgetRef ref) async {
    final cities = await ref.read(citiesProvider.future);
    if (!context.mounted) return;
    final city = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (ctx, controller) => ListView.builder(
          controller: controller,
          itemCount: cities.length,
          itemBuilder: (ctx, i) => ListTile(
            title: Text(cities[i].nameAr),
            onTap: () => Navigator.pop(ctx, cities[i]),
          ),
        ),
      ),
    );
    if (city == null) return;
    await ref
        .read(savedLocationProvider.notifier)
        .set(
          SavedLocation(
            lat: city.lat,
            lng: city.lng,
            label: city.nameAr,
            countryCode: city.countryCode,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(l.chooseCity, style: t.titleMedium),
            const SizedBox(height: 8),
            Text(
              l.chooseCityHint,
              textAlign: TextAlign.center,
              style: t.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _useLocation(context, ref),
              icon: const Icon(Icons.my_location),
              label: Text(l.useMyLocation),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _pickCity(context, ref),
              icon: const Icon(Icons.location_city),
              label: Text(l.pickCityManually),
            ),
          ],
        ),
      ),
    );
  }
}
