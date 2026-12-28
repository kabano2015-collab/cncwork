import 'thread_standard_data.dart';

class MetricThread {
  final String designation;
  final double diameter;
  final double pitch;
  final String standard;
  final bool isDiscouraged;

  const MetricThread({
    required this.designation,
    required this.diameter,
    required this.pitch,
    this.standard = 'ГОСТ / ISO',
    this.isDiscouraged = false,
  });
}

class ThreadResult {
  final double nominalDiameter;
  final double pitch;
  final double tapDrillDiameter;
  final double rpm;
  final double feed;

  const ThreadResult({
    required this.nominalDiameter,
    required this.pitch,
    required this.tapDrillDiameter,
    required this.rpm,
    required this.feed,
  });
}

class ThreadCalculator {
  // Старый список сохраняем для совместимости.
  static const List<MetricThread> coarseThreads = [
    MetricThread(designation: 'M3', diameter: 3, pitch: 0.5),
    MetricThread(designation: 'M4', diameter: 4, pitch: 0.7),
    MetricThread(designation: 'M5', diameter: 5, pitch: 0.8),
    MetricThread(designation: 'M6', diameter: 6, pitch: 1.0),
    MetricThread(designation: 'M8', diameter: 8, pitch: 1.25),
    MetricThread(designation: 'M10', diameter: 10, pitch: 1.5),
    MetricThread(designation: 'M12', diameter: 12, pitch: 1.75),
    MetricThread(designation: 'M14', diameter: 14, pitch: 2.0),
    MetricThread(designation: 'M16', diameter: 16, pitch: 2.0),
    MetricThread(designation: 'M18', diameter: 18, pitch: 2.5),
    MetricThread(designation: 'M20', diameter: 20, pitch: 2.5),
    MetricThread(designation: 'M22', diameter: 22, pitch: 2.5),
    MetricThread(designation: 'M24', diameter: 24, pitch: 3.0),
    MetricThread(designation: 'M27', diameter: 27, pitch: 3.0),
    MetricThread(designation: 'M30', diameter: 30, pitch: 3.5),
  ];

  // Полный каталог ГОСТ M3-M100.
  static final List<MetricThread> standardThreads = [
    for (final diameter in ThreadStandardData.diameters)
      for (final pitch in ThreadStandardData.pitchesFor(diameter))
        MetricThread(
          designation: 'M${_format(diameter)}×${_format(pitch)}',
          diameter: diameter,
          pitch: pitch,
          isDiscouraged: ThreadStandardData.isDiscouraged(diameter, pitch),
        ),
  ];

  // Форматирование чисел без лишних нулей.
  static String _format(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  // Получение всех шагов для выбранного диаметра.
  static List<double> pitchesFor(double diameter) {
    return ThreadStandardData.pitchesFor(diameter);
  }

  // Получение резьб по выбранному диаметру.
  static List<MetricThread> threadsForDiameter(double diameter) {
    return standardThreads
        .where((thread) => thread.diameter == diameter)
        .toList();
  }

  // Поиск конкретной резьбы.
  static MetricThread? findThread(double diameter, double pitch) {
    for (final thread in standardThreads) {
      if (thread.diameter == diameter && thread.pitch == pitch) {
        return thread;
      }
    }
    return null;
  }

  // Проверка существования сочетания диаметра и шага.
  static bool isSupported(double diameter, double pitch) {
    return ThreadStandardData.isSupported(diameter, pitch);
  }

  // Приближённый расчёт отверстия под режущий метчик.
  static double calculateTapDrill({
    required double diameter,
    required double pitch,
  }) {
    if (diameter <= 0 || pitch <= 0 || pitch >= diameter) {
      throw ArgumentError('Проверьте диаметр и шаг резьбы');
    }

    return diameter - pitch;
  }

  // Подача при синхронном нарезании резьбы.
  static double calculateFeed({required double rpm, required double pitch}) {
    if (rpm <= 0 || pitch <= 0) {
      throw ArgumentError('Обороты и шаг должны быть больше нуля');
    }

    return rpm * pitch;
  }

  static ThreadResult calculateTap({
    required MetricThread thread,
    required double rpm,
  }) {
    return ThreadResult(
      nominalDiameter: thread.diameter,
      pitch: thread.pitch,
      tapDrillDiameter: calculateTapDrill(
        diameter: thread.diameter,
        pitch: thread.pitch,
      ),
      rpm: rpm,
      feed: calculateFeed(rpm: rpm, pitch: thread.pitch),
    );
  }
}
