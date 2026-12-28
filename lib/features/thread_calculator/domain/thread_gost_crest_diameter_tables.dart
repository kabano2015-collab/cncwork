/// Таблицы 3 и 4 ГОСТ 16093-2004.
/// Допуски диаметров выступов: d наружной резьбы и D1 внутренней резьбы.
/// Все значения — в микрометрах. Значения в скобках сохранены как табличные.
class ThreadGostCrestDiameterTables {
  static const double _epsilon = 0.000001;

  /// Таблица 3: наружный диаметр d. Степени точности 4, 6, 8.
  static final Map<double, Map<int, int>> external = {
    0.2: {4: 36, 6: 56},
    0.25: {4: 42, 6: 67},
    0.3: {4: 48, 6: 75},
    0.35: {4: 53, 6: 85},
    0.4: {4: 60, 6: 95},
    0.45: {4: 63, 6: 100},
    0.5: {4: 67, 6: 106},
    0.6: {4: 80, 6: 125},
    0.7: {4: 90, 6: 140},
    0.75: {4: 90, 6: 140},
    0.8: {4: 95, 6: 150, 8: 236},
    1.0: {4: 112, 6: 180, 8: 280},
    1.25: {4: 132, 6: 212, 8: 335},
    1.5: {4: 150, 6: 236, 8: 375},
    1.75: {4: 170, 6: 265, 8: 425},
    2.0: {4: 180, 6: 280, 8: 450},
    2.5: {4: 212, 6: 335, 8: 530},
    3.0: {4: 236, 6: 375, 8: 600},
    3.5: {4: 265, 6: 425, 8: 670},
    4.0: {4: 300, 6: 475, 8: 750},
    4.5: {4: 315, 6: 500, 8: 800},
    5.0: {4: 335, 6: 530, 8: 850},
    5.5: {4: 355, 6: 560, 8: 900},
    6.0: {4: 375, 6: 600, 8: 950},
    8.0: {4: 450, 6: 710, 8: 1180},
  };

  /// Таблица 4: внутренний диаметр D1. Степени точности 4–8.
  static final Map<double, Map<int, int>> internal = {
    0.2: {4: 38, 5: 48, 6: 60},
    0.25: {4: 45, 5: 56, 6: 71},
    0.3: {4: 53, 5: 67, 6: 85},
    0.35: {4: 63, 5: 80, 6: 100},
    0.4: {4: 71, 5: 90, 6: 112},
    0.45: {4: 80, 5: 100, 6: 125},
    0.5: {4: 90, 5: 112, 6: 140, 7: 180},
    0.6: {4: 100, 5: 125, 6: 160, 7: 200},
    0.7: {4: 112, 5: 140, 6: 180, 7: 224},
    0.75: {4: 118, 5: 150, 6: 190, 7: 236},
    0.8: {4: 125, 5: 160, 6: 200, 7: 250, 8: 315},
    1.0: {4: 150, 5: 190, 6: 236, 7: 300, 8: 375},
    1.25: {4: 170, 5: 212, 6: 265, 7: 335, 8: 425},
    1.5: {4: 190, 5: 236, 6: 300, 7: 375, 8: 475},
    1.75: {4: 212, 5: 265, 6: 335, 7: 425, 8: 530},
    2.0: {4: 236, 5: 300, 6: 375, 7: 475, 8: 600},
    2.5: {4: 280, 5: 355, 6: 450, 7: 560, 8: 710},
    3.0: {4: 315, 5: 400, 6: 500, 7: 630, 8: 800},
    3.5: {4: 355, 5: 450, 6: 560, 7: 710, 8: 900},
    4.0: {4: 375, 5: 475, 6: 600, 7: 750, 8: 950},
    4.5: {4: 425, 5: 530, 6: 670, 7: 850, 8: 1060},
    5.0: {4: 450, 5: 560, 6: 710, 7: 900, 8: 1120},
    5.5: {4: 475, 5: 600, 6: 750, 7: 950, 8: 1180},
    6.0: {4: 500, 5: 630, 6: 800, 7: 1000, 8: 1250},
    8.0: {4: 630, 5: 800, 6: 1000, 7: 1250, 8: 1600},
  };

  static double? _findPitchKey(Map<double, Map<int, int>> table, double pitch) {
    for (final key in table.keys) {
      if ((key - pitch).abs() <= _epsilon) return key;
    }
    return null;
  }

  static int _lookup({
    required Map<double, Map<int, int>> table,
    required double pitch,
    required int accuracy,
    required String tableNumber,
    required String diameterSymbol,
  }) {
    final pitchKey = _findPitchKey(table, pitch);
    final value = pitchKey == null ? null : table[pitchKey]?[accuracy];
    if (value == null) {
      throw UnsupportedError(
        'Нет значения для $diameterSymbol: шаг $pitch мм, '
        'степень точности $accuracy (таблица $tableNumber '
        'ГОСТ 16093-2004).',
      );
    }
    return value;
  }

  static int externalFor({required double pitch, required int accuracy}) =>
      _lookup(
        table: external,
        pitch: pitch,
        accuracy: accuracy,
        tableNumber: '3',
        diameterSymbol: 'd наружной резьбы',
      );

  static int internalFor({required double pitch, required int accuracy}) =>
      _lookup(
        table: internal,
        pitch: pitch,
        accuracy: accuracy,
        tableNumber: '4',
        diameterSymbol: 'D1 внутренней резьбы',
      );
}
