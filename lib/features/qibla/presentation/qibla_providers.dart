import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer_times/presentation/prayer_providers.dart';
import '../data/qibla_math.dart';

class CompassReading {
  const CompassReading({required this.heading, this.accuracy});
  final double heading;
  final double? accuracy;
}

/// Compass readings; a `null` value means the device has no usable compass.
/// Overridable in tests.
final compassEventsProvider = StreamProvider<CompassReading?>((ref) {
  final ctl = StreamController<CompassReading?>();
  final raw = FlutterCompass.events;
  var gotAny = false;
  StreamSubscription<CompassEvent>? sub;
  Timer? timer;

  void none() {
    if (!gotAny && !ctl.isClosed) ctl.add(null);
  }

  if (raw == null) {
    none();
  } else {
    timer = Timer(const Duration(seconds: 2), none);
    sub = raw.listen(
      (e) {
        final h = e.heading;
        if (h == null || !h.isFinite) return;
        gotAny = true;
        ctl.add(
          CompassReading(heading: (h % 360 + 360) % 360, accuracy: e.accuracy),
        );
      },
      onError: (_) => none(),
      onDone: none,
    );
  }
  ref.onDispose(() {
    timer?.cancel();
    sub?.cancel();
    ctl.close();
  });
  return ctl.stream;
});

sealed class QiblaState {
  const QiblaState();
}

class QiblaNeedsLocation extends QiblaState {
  const QiblaNeedsLocation();
}

class QiblaLoading extends QiblaState {
  const QiblaLoading();
}

class QiblaStatic extends QiblaState {
  const QiblaStatic({
    required this.bearing,
    required this.distanceKm,
    required this.label,
  });
  final double bearing;
  final double distanceKm;
  final String label;
}

class QiblaLive extends QiblaState {
  const QiblaLive({
    required this.bearing,
    required this.distanceKm,
    required this.label,
    required this.smoothedHeading,
    required this.delta,
    required this.aligned,
    required this.needsCalibration,
  });
  final double bearing;
  final double distanceKm;
  final String label;
  final double smoothedHeading;
  final double delta;
  final bool aligned;
  final bool needsCalibration;
}

const _calibrationThresholdDeg = 25.0;

class QiblaNotifier extends Notifier<QiblaState> {
  double? _heading;
  final _tracker = AlignmentTracker();
  double _bearing = 0, _distance = 0;
  String _label = '';

  @override
  QiblaState build() {
    final loc = ref.watch(savedLocationProvider);
    _heading = null;
    if (loc == null) return const QiblaNeedsLocation();
    _bearing = qiblaBearing(loc.lat, loc.lng);
    _distance = distanceToMakkahKm(loc.lat, loc.lng);
    _label = compassLabelAr(_bearing);
    ref.listen(compassEventsProvider, (_, next) => _apply(next));
    final latest = ref.read(compassEventsProvider);
    return latest.hasValue ? _stateFor(latest.value) : const QiblaLoading();
  }

  void _apply(AsyncValue<CompassReading?> v) {
    if (!v.hasValue) return;
    state = _stateFor(v.value);
  }

  QiblaState _stateFor(CompassReading? r) {
    if (r == null) {
      return QiblaStatic(
        bearing: _bearing,
        distanceKm: _distance,
        label: _label,
      );
    }
    final smoothed = smoothHeading(_heading, r.heading);
    _heading = smoothed;
    final delta = signedDelta(_bearing, smoothed);
    return QiblaLive(
      bearing: _bearing,
      distanceKm: _distance,
      label: _label,
      smoothedHeading: smoothed,
      delta: delta,
      aligned: _tracker.update(delta),
      needsCalibration:
          r.accuracy != null && r.accuracy! > _calibrationThresholdDeg,
    );
  }
}

final qiblaStateProvider = NotifierProvider<QiblaNotifier, QiblaState>(
  QiblaNotifier.new,
);
