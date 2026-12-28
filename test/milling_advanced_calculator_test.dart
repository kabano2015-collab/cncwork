import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/milling_calculator/domain/milling_calculator.dart';

void main() {
  group('Advanced milling calculator', () {
    test('interpolates spindle power and torque by rpm', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 62.831853,
          feedPerTooth: 0.04,
          axialDepth: 2,
          radialWidth: 3,
          specificCuttingForce: 1000,
          spindleCurve: [
            SpindleLimitPoint(rpm: 500, maxPowerKw: 3, maxTorqueNm: 60),
            SpindleLimitPoint(rpm: 1500, maxPowerKw: 6, maxTorqueNm: 40),
            SpindleLimitPoint(rpm: 3000, maxPowerKw: 6, maxTorqueNm: 19),
          ],
        ),
      );

      expect(result.spindleRpm, closeTo(2000, 0.1));
      expect(result.maxPowerAvailableKw, closeTo(6, 0.01));
      // Linear interpolation: 40 + (19 - 40) * (500 / 1500) = 33 Nm.
      expect(result.maxTorqueAvailableNm, closeTo(33, 0.1));
    });

    test('reduces feed when calculated power exceeds curve limit', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 62.831853,
          feedPerTooth: 0.1,
          axialDepth: 5,
          radialWidth: 5,
          specificCuttingForce: 2000,
          spindleCurve: [
            SpindleLimitPoint(rpm: 500, maxPowerKw: 0.3, maxTorqueNm: 1.5),
            SpindleLimitPoint(rpm: 1500, maxPowerKw: 0.3, maxTorqueNm: 1.5),
            SpindleLimitPoint(rpm: 3000, maxPowerKw: 0.3, maxTorqueNm: 1.5),
          ],
        ),
      );

      expect(result.cuttingPowerKw, lessThanOrEqualTo(0.3001));
      expect(result.torqueNm, lessThanOrEqualTo(1.5001));
      expect(result.appliedLimits, isNotEmpty);
      expect(result.feedPerMinute, lessThan(result.requestedFeedPerMinute));
    });

    test('calculates chip thickness and engagement ratios', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 100,
          feedPerTooth: 0.05,
          axialDepth: 4,
          radialWidth: 2,
          toolOverhang: 40,
        ),
      );

      expect(result.radialEngagementRatio, closeTo(0.2, 0.0001));
      expect(result.axialEngagementRatio, closeTo(0.4, 0.0001));
      expect(result.chipThicknessMax, greaterThan(0));
      expect(result.stabilityIndex, inInclusiveRange(0, 100));
    });

    test('supports each milling tool type', () {
      for (final type in MillingToolType.values) {
        final result = MillingCalculator.calculate(
          MillingInput(
            toolDiameter: 20,
            teeth: 6,
            cuttingSpeed: 100,
            feedPerTooth: 0.04,
            axialDepth: 2,
            radialWidth: 5,
            toolType: type,
          ),
        );
        expect(result.spindleRpm, greaterThan(0));
      }
    });
  });
}
