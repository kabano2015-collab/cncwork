import 'package:cncwork/alignment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('positive deviation is B minus', () {
    final r = calculateAlignment(distance: 200, deviation: 2, currentB: 90)!;
    expect(r.correction, closeTo(-0.5729387, 0.0000001));
    expect(r.targetB, closeTo(89.4270613, 0.0000001));
    expect(r.direction, 'B−');
  });
  test('negative deviation is B plus', () {
    final r = calculateAlignment(distance: 200, deviation: -2, currentB: 90)!;
    expect(r.correction, closeTo(0.5729387, 0.0000001));
    expect(r.targetB, closeTo(90.5729387, 0.0000001));
    expect(r.direction, 'B+');
  });
  test('no movement for zero deviation', () {
    final r = calculateAlignment(distance: 500, deviation: 0, currentB: -15)!;
    expect(r.correction, 0);
    expect(r.targetB, 345);
  });
  test('positive deviation crosses B0 backwards', () {
    final r = calculateAlignment(distance: 785, deviation: 5, currentB: 0)!;
    expect(r.correction, closeTo(-0.364935, 0.0001));
    expect(r.targetB, closeTo(359.635065, 0.0001));
    expect(r.direction, 'B−');
    expect(formatTargetB(r.targetB), '359,6351°');
  });
  test('negative deviation crosses B360 forwards', () {
    final r = calculateAlignment(
      distance: 785,
      deviation: -5,
      currentB: 359.9,
    )!;
    expect(r.correction, closeTo(0.364935, 0.0001));
    expect(r.targetB, closeTo(0.264935, 0.0001));
    expect(r.direction, 'B+');
  });
  test('rounding to 360 shows zero instead', () {
    expect(formatTargetB(359.99999), '0,0000°');
    expect(formatTargetB(360), '0,0000°');
  });
  test('invalid input and non-finite values', () {
    for (final x in [0.0, -1.0, double.infinity, double.nan]) {
      expect(
        calculateAlignment(distance: x, deviation: 1, currentB: 0),
        isNull,
      );
    }
    expect(
      calculateAlignment(distance: null, deviation: 1, currentB: 0),
      isNull,
    );
    expect(
      calculateAlignment(distance: 1, deviation: double.nan, currentB: 0),
      isNull,
    );
    expect(
      calculateAlignment(distance: 1, deviation: 1, currentB: double.infinity),
      isNull,
    );
  });
  test('sign and comma on phone', () {
    expect(parseMeasurement('−0,25'), -0.25);
    expect(parseMeasurement('1,5'), 1.5);
    expect(parseMeasurement('-'), isNull);
    expect(parseMeasurement('1e3'), isNull);
    expect(toggleSign('0,25'), '-0,25');
    expect(toggleSign('-0,25'), '0,25');
    expect(toggleSign(''), '-');
  });
}
