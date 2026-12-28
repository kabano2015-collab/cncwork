import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/milling_calculator/domain/milling_calculator.dart';

void main() {
  group('MillingCalculator machine limits', () {
    const base = MillingInput(
      toolDiameter: 10,
      teeth: 4,
      cuttingSpeed: 180,
      feedPerTooth: 0.05,
      axialDepth: 2,
      radialWidth: 5,
      specificCuttingForce: 1200,
    );

    test('calculates baseline rpm, feed, power and torque', () {
      final result = MillingCalculator.calculate(base);
      expect(result.spindleRpm, closeTo(5729.58, 0.02));
      expect(result.feedPerMinute, closeTo(1145.92, 0.05));
      expect(result.cuttingPowerKw, isNotNull);
      expect(result.torqueNm, isNotNull);
    });

    test('limits spindle rpm and proportionally lowers feed', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 180,
          feedPerTooth: 0.05,
          axialDepth: 2,
          radialWidth: 5,
          maxSpindleRpm: 3000,
        ),
      );
      expect(result.spindleRpm, 3000);
      expect(result.feedPerMinute, closeTo(600, 0.001));
      expect(result.appliedLimits, isNotEmpty);
    });

    test('limits power and torque by reducing feed when kc is provided', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 180,
          feedPerTooth: 0.05,
          axialDepth: 2,
          radialWidth: 5,
          specificCuttingForce: 1200,
          maxPowerKw: 0.1,
          maxTorqueNm: 0.2,
        ),
      );
      expect(result.cuttingPowerKw, lessThanOrEqualTo(0.1001));
      expect(result.torqueNm, lessThanOrEqualTo(0.2001));
      expect(result.appliedLimits, isNotEmpty);
    });

    test('warns when power or torque cannot be checked without kc', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 180,
          feedPerTooth: 0.05,
          axialDepth: 2,
          radialWidth: 5,
          maxPowerKw: 5,
          maxTorqueNm: 20,
        ),
      );
      expect(result.warnings, isNotEmpty);
    });
  });
}
