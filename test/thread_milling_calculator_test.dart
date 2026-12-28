import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_milling_calculator.dart';

void main() {
  const input = ThreadMillingInput(
    type: ThreadMillingType.internal,
    nominalDiameter: 10,
    pitch: 1.5,
    axialLength: 20,
    toolDiameter: 6,
    teeth: 3,
    cuttingSpeed: 80,
    feedPerTooth: 0.03,
  );

  test('Расчёт внутренней резьбы M10', () {
    final result = ThreadMillingCalculator.calculate(input: input);

    expect(result.spindleSpeed, closeTo(4244.13, 0.1));
    expect(result.toolPathRadius, closeTo(2.0, 0.001));
    expect(result.numberOfTurns, closeTo(13.3333, 0.001));
    expect(result.axialMovementPerTurn, closeTo(1.5, 0.001));
    expect(result.circularFeed, closeTo(381.97, 0.1));
  });

  test('Расчёт наружной резьбы', () {
    final result = ThreadMillingCalculator.calculate(
      input: ThreadMillingInput(
        type: ThreadMillingType.external,
        nominalDiameter: 10,
        pitch: 1.5,
        axialLength: 20,
        toolDiameter: 6,
        teeth: 3,
        cuttingSpeed: 80,
        feedPerTooth: 0.03,
      ),
    );

    expect(result.toolPathRadius, closeTo(8.0, 0.001));
  });

  test('Нулевой диаметр инструмента вызывает ошибку', () {
    expect(
      () => ThreadMillingCalculator.calculate(
        input: ThreadMillingInput(
          type: ThreadMillingType.internal,
          nominalDiameter: 10,
          pitch: 1.5,
          axialLength: 20,
          toolDiameter: 0,
          teeth: 3,
          cuttingSpeed: 80,
          feedPerTooth: 0.03,
        ),
      ),
      throwsArgumentError,
    );
  });
}
