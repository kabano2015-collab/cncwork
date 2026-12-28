/// Табличные значения ГОСТ 16093-2004.
/// Все допуски и отклонения — в микрометрах.
/// Степень точности — 6.
///
/// Важно:
/// - таблицы 3 и 4 зависят от шага;
/// - таблицы 5 и 6 зависят от диапазона диаметра и шага;
/// - таблица 7 задаёт основное отклонение g.
///
/// Значения оставлены только там, где они присутствуют
/// в предоставленном пользователем наборе данных.
class ThreadGostToleranceTables {
  static const double _epsilon = 0.000001;

  static final Map<double, int> externalMajorTolerance = {
    0.2: 56,
    0.25: 67,
    0.3: 75,
    0.35: 85,
    0.4: 95,
    0.45: 100,
    0.5: 106,
    0.6: 125,
    0.7: 140,
    0.75: 140,
    0.8: 150,
    1.0: 180,
    1.25: 212,
    1.5: 236,
    1.75: 265,
    2.0: 280,
    2.5: 335,
    3.0: 375,
    3.5: 425,
    4.0: 475,
    4.5: 500,
    5.0: 530,
    5.5: 560,
    6.0: 600,
    8.0: 710,
  };

  static final Map<double, int> internalMinorTolerance = {
    0.2: 60,
    0.25: 71,
    0.3: 85,
    0.35: 100,
    0.4: 112,
    0.45: 125,
    0.5: 140,
    0.6: 160,
    0.7: 180,
    0.75: 190,
    0.8: 200,
    1.0: 236,
    1.25: 265,
    1.5: 300,
    1.75: 335,
    2.0: 375,
    2.5: 450,
    3.0: 500,
    3.5: 560,
    4.0: 600,
    4.5: 670,
    5.0: 710,
    5.5: 750,
    6.0: 800,
    8.0: 1000,
  };

  /// Таблица 5: допуск среднего диаметра наружной резьбы.
  static final Map<int, Map<double, int>> externalPitchTolerance = {
    0: {0.25: 56, 0.35: 67, 0.5: 75, 0.6: 85, 0.7: 90, 0.75: 90, 0.8: 95},
    1: {0.25: 63, 0.35: 71, 0.5: 85, 0.75: 100, 1.0: 112, 1.25: 118, 1.5: 132},
    2: {
      0.35: 75,
      0.5: 90,
      0.75: 106,
      1.0: 118,
      1.25: 132,
      1.5: 140,
      1.75: 150,
      2.0: 160,
      2.5: 170,
    },
    3: {
      0.5: 95,
      0.75: 112,
      1.0: 125,
      1.5: 150,
      2.0: 170,
      3.0: 200,
      3.5: 212,
      4.0: 224,
      4.5: 236,
    },
    4: {
      0.5: 100,
      0.75: 118,
      1.0: 140,
      1.5: 160,
      2.0: 180,
      3.0: 212,
      4.0: 236,
      5.0: 250,
      5.5: 265,
      6.0: 280,
    },
    5: {0.75: 125, 1.0: 150, 1.5: 170, 2.0: 190, 3.0: 224, 4.0: 250, 6.0: 300},
  };

  /// Таблица 6: допуск среднего диаметра внутренней резьбы.
  static final Map<int, Map<double, int>> internalPitchTolerance = {
    0: {0.35: 90, 0.5: 100, 0.6: 112, 0.7: 118, 0.75: 118, 0.8: 125},
    1: {0.25: 85, 0.35: 95, 0.5: 112, 0.75: 132, 1.0: 150, 1.25: 160, 1.5: 180},
    2: {
      0.35: 100,
      0.5: 118,
      0.75: 140,
      1.0: 160,
      1.25: 180,
      1.5: 190,
      1.75: 200,
      2.0: 212,
      2.5: 224,
    },
    3: {
      0.5: 125,
      0.75: 150,
      1.0: 170,
      1.5: 200,
      2.0: 224,
      3.0: 265,
      3.5: 280,
      4.0: 300,
      4.5: 315,
    },
    4: {
      0.5: 132,
      0.75: 160,
      1.0: 190,
      1.5: 212,
      2.0: 236,
      3.0: 280,
      4.0: 315,
      5.0: 335,
      5.5: 355,
      6.0: 375,
    },
    5: {0.75: 170, 1.0: 200, 1.5: 224, 2.0: 250, 3.0: 300, 4.0: 335, 6.0: 400},
  };

  /// Таблица 7: основное отклонение g.
  static final Map<double, int> externalGDeviation = {
    0.2: -17,
    0.25: -18,
    0.3: -18,
    0.35: -19,
    0.4: -19,
    0.45: -20,
    0.5: -20,
    0.6: -21,
    0.7: -22,
    0.75: -22,
    0.8: -24,
    1.0: -26,
    1.25: -28,
    1.5: -32,
    1.75: -34,
    2.0: -38,
    2.5: -42,
    3.0: -48,
    3.5: -53,
    4.0: -60,
    4.5: -63,
    5.0: -71,
    5.5: -75,
    6.0: -80,
    8.0: -100,
  };

  /// Возвращает номер диапазона диаметра по таблицам 5 и 6.
  static int diameterRange(double diameter) {
    if (diameter > 2.8 && diameter <= 5.6) return 0;
    if (diameter > 5.6 && diameter <= 11.2) return 1;
    if (diameter > 11.2 && diameter <= 22.4) return 2;
    if (diameter > 22.4 && diameter <= 45.0) return 3;
    if (diameter > 45.0 && diameter <= 90.0) return 4;
    if (diameter > 90.0 && diameter <= 180.0) return 5;

    throw UnsupportedError(
      'Диаметр $diameter мм отсутствует в таблицах допусков.',
    );
  }

  static int _lookup(Map<double, int> table, double pitch, String tableName) {
    for (final entry in table.entries) {
      if ((entry.key - pitch).abs() < _epsilon) {
        return entry.value;
      }
    }

    throw UnsupportedError('Нет значения шага $pitch мм в таблице $tableName.');
  }

  static int _lookupRange(
    Map<int, Map<double, int>> table,
    double diameter,
    double pitch,
    String tableName,
  ) {
    final range = diameterRange(diameter);
    final values = table[range];

    if (values == null) {
      throw UnsupportedError(
        'Нет диапазона №$range для диаметра $diameter мм '
        'в таблице $tableName.',
      );
    }

    return _lookup(values, pitch, tableName);
  }

  static int externalMajorToleranceFor(double pitch) =>
      _lookup(externalMajorTolerance, pitch, '3');

  static int internalMinorToleranceFor(double pitch) =>
      _lookup(internalMinorTolerance, pitch, '4');

  static int externalPitchToleranceFor(double diameter, double pitch) =>
      _lookupRange(externalPitchTolerance, diameter, pitch, '5');

  static int internalPitchToleranceFor(double diameter, double pitch) =>
      _lookupRange(internalPitchTolerance, diameter, pitch, '6');

  static int externalGDeviationFor(double pitch) =>
      _lookup(externalGDeviation, pitch, '7');
}
