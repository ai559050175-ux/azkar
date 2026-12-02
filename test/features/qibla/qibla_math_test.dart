import 'package:azkar/features/qibla/data/qibla_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bearings for known cities (within 1 degree)', () {
    expect(qiblaBearing(30.0444, 31.2357), closeTo(136, 1));
    expect(qiblaBearing(51.5074, -0.1278), closeTo(119, 1));
    expect(qiblaBearing(40.7128, -74.0060), closeTo(58.5, 1));
    expect(qiblaBearing(-6.2088, 106.8456), closeTo(295, 1));
  });

  test('Mecca itself gives finite numbers', () {
    final b = qiblaBearing(21.4225241, 39.8261818);
    final d = distanceToMakkahKm(21.4225241, 39.8261818);
    expect(b.isFinite, isTrue);
    expect(d, lessThan(1));
  });

  test('Cairo distance is about 1280 km', () {
    expect(distanceToMakkahKm(30.0444, 31.2357), closeTo(1280, 30));
  });

  test('signedDelta wraps around north', () {
    expect(signedDelta(2, 358), closeTo(4, 1e-9));
    expect(signedDelta(358, 2), closeTo(-4, 1e-9));
    expect(signedDelta(180, 0), predicate<double>((v) => v.abs() == 180));
    expect(signedDelta(90, 90), 0);
  });

  test('compass labels in Arabic', () {
    expect(compassLabelAr(0), 'شمال');
    expect(compassLabelAr(90), 'شرق');
    expect(compassLabelAr(225), 'جنوب غرب');
    expect(compassLabelAr(350), 'شمال');
    expect(compassLabelAr(136), 'جنوب شرق');
  });

  test('smoothHeading is circular', () {
    final s = smoothHeading(359, 1);
    expect(signedDelta(s, 0).abs(), lessThan(2));
    expect(smoothHeading(null, 123), 123);
  });

  test('alignment tracker uses hysteresis', () {
    final t = AlignmentTracker();
    expect(t.update(4), isFalse);
    expect(t.update(2), isTrue);
    expect(t.update(5), isTrue);
    expect(t.update(-5.9), isTrue);
    expect(t.update(7), isFalse);
    expect(t.update(4), isFalse);
    expect(t.update(-2.9), isTrue);
  });
}
