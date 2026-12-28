import 'dart:math';

enum ThreadMillingType { internal, external }

class ThreadMillingInput {
  final ThreadMillingType type;

  // Геометрия резьбы
  final double nominalDiameter;
  final double pitch;
  final double axialLength;

  // Геометрия инструмента
  final double toolDiameter;
  final int teeth;

  // Режимы обработки
  final double cuttingSpeed;
  final double feedPerTooth;

  const ThreadMillingInput({
    required this.type,
    required this.nominalDiameter,
    required this.pitch,
    required this.axialLength,
    required this.toolDiameter,
    required this.teeth,
    required this.cuttingSpeed,
    required this.feedPerTooth,
  });
}

class ThreadMillingResult {
  final double spindleSpeed;
  final double circularFeed;
  final double programmedHelicalFeed;
  final double toolPathRadius;
  final double numberOfTurns;
  final double axialLength;
  final double axialMovementPerTurn;
  final double helixAngle;

  const ThreadMillingResult({
    required this.spindleSpeed,
    required this.circularFeed,
    required this.programmedHelicalFeed,
    required this.toolPathRadius,
    required this.numberOfTurns,
    required this.axialLength,
    required this.axialMovementPerTurn,
    required this.helixAngle,
  });
}

class ThreadMillingCalculator {
  static ThreadMillingResult calculate({required ThreadMillingInput input}) {
    // Проверка входных данных
    if (!input.nominalDiameter.isFinite ||
        !input.pitch.isFinite ||
        !input.axialLength.isFinite ||
        !input.toolDiameter.isFinite ||
        !input.cuttingSpeed.isFinite ||
        !input.feedPerTooth.isFinite) {
      throw ArgumentError('Введены некорректные значения');
    }

    if (input.nominalDiameter <= 0 ||
        input.pitch <= 0 ||
        input.axialLength <= 0 ||
        input.toolDiameter <= 0 ||
        input.cuttingSpeed <= 0 ||
        input.feedPerTooth <= 0 ||
        input.teeth <= 0) {
      throw ArgumentError('Все параметры должны быть больше нуля');
    }

    // Предварительный радиус траектории центра фрезы.
    final double pathRadius;

    if (input.type == ThreadMillingType.internal) {
      pathRadius = (input.nominalDiameter - input.toolDiameter) / 2;
    } else {
      pathRadius = (input.nominalDiameter + input.toolDiameter) / 2;
    }

    if (pathRadius <= 0) {
      throw ArgumentError('Невозможно рассчитать радиус траектории');
    }

    // Частота вращения шпинделя.
    final spindleSpeed =
        (1000 * input.cuttingSpeed) / (3.141592653589793 * input.toolDiameter);

    // Подача центра инструмента по окружности.
    final circularFeed = input.feedPerTooth * input.teeth * spindleSpeed;

    // Количество оборотов винтовой траектории.
    final numberOfTurns = input.axialLength / input.pitch;

    // Осевое перемещение за один полный оборот.
    final axialMovementPerTurn = input.pitch;

    // Угол винтовой линии.
    final helixAngle =
        atan(input.pitch / (2 * 3.141592653589793 * pathRadius)) *
        180 /
        3.141592653589793;

    // Коррекция подачи на винтовую составляющую.
    final programmedHelicalFeed =
        circularFeed *
        sqrt(1 + pow(input.pitch / (2 * 3.141592653589793 * pathRadius), 2));

    return ThreadMillingResult(
      spindleSpeed: spindleSpeed,
      circularFeed: circularFeed,
      programmedHelicalFeed: programmedHelicalFeed,
      toolPathRadius: pathRadius,
      numberOfTurns: numberOfTurns,
      axialLength: input.axialLength,
      axialMovementPerTurn: axialMovementPerTurn,
      helixAngle: helixAngle,
    );
  }
}
