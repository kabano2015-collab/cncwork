import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/milling_calculator/domain/milling_calculator.dart';

void main() {
  group('MillingCalculator', () {
    test('calculates spindle speed and feed rate', () {
      final result = MillingCalculator.calculate(
        const MillingInput(
          toolDiameter: 10,
          teeth: 4,
          cuttingSpeed: 180,
          feedPerTooth: 0.05,
          axialDepth: 2,
          radialWidth: 5,
        ),
      );

      expect(result.spindleRpm, closeTo(5729.58, 0.02));
      expect(result.feedPerMinute, closeTo(1145.92, 0.05));
      expect(result.materialRemovalRate, closeTo(11.4592, 0.01));
    });

    test('rejects zero cutter diameter', () {
      expect(
        () => MillingCalculator.calculate(
          const MillingInput(
            toolDiameter: 0,
            teeth: 4,
            cuttingSpeed: 180,
            feedPerTooth: 0.05,
            axialDepth: 2,
            radialWidth: 5,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
