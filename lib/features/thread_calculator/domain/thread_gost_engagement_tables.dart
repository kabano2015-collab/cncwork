/// Таблица 8 ГОСТ 16093-2004.
/// Границы длины свинчивания для групп S, N и L, мм.
/// Для каждой строки хранятся верхняя граница S и верхняя граница N.
/// S: l <= sMax; N: sMax < l <= nMax; L: l > nMax.
class ThreadGostEngagementTables {
  static const double _epsilon = 0.000001;

  // Диапазон номинального диаметра -> шаг -> [S max, N max].
  static final Map<int, Map<double, List<double>>> _table = {
    0: {
      0.25: [0.7, 2.1],
      0.35: [1.0, 3.0],
      0.5: [1.5, 4.5],
      0.6: [1.7, 5.0],
      0.7: [2.0, 6.0],
      0.75: [2.2, 6.7],
      0.8: [2.5, 7.5],
    },
    1: {
      0.25: [0.8, 2.4],
      0.35: [1.1, 3.4],
      0.5: [1.6, 4.7],
      0.75: [2.4, 7.1],
      1.0: [3.0, 9.0],
      1.25: [4.0, 12.0],
      1.5: [5.0, 15.0],
    },
    2: {
      0.35: [1.3, 3.8],
      0.5: [1.8, 5.5],
      0.75: [2.8, 8.3],
      1.0: [3.8, 11.0],
      1.25: [4.5, 13.0],
      1.5: [5.6, 16.0],
      1.75: [6.0, 18.0],
      2.0: [8.0, 24.0],
      2.5: [10.0, 30.0],
    },
    3: {
      0.5: [2.1, 6.3],
      0.75: [3.1, 9.5],
      1.0: [4.0, 12.0],
      1.5: [6.3, 19.0],
      2.0: [8.5, 25.0],
      3.0: [12.0, 36.0],
      3.5: [15.0, 45.0],
      4.0: [18.0, 53.0],
      4.5: [21.0, 63.0],
    },
    4: {
      0.5: [2.4, 7.1],
      0.75: [3.6, 11.0],
      1.0: [4.8, 14.0],
      1.5: [7.5, 22.0],
      2.0: [9.5, 28.0],
      3.0: [15.0, 45.0],
      4.0: [19.0, 56.0],
      5.0: [24.0, 71.0],
      5.5: [28.0, 85.0],
      6.0: [32.0, 95.0],
    },
    5: {
      0.75: [4.2, 12.0],
      1.0: [5.6, 16.0],
      1.5: [8.3, 25.0],
      2.0: [12.0, 36.0],
      3.0: [18.0, 53.0],
      4.0: [24.0, 71.0],
      6.0: [36.0, 106.0],
      8.0: [45.0, 132.0],
    },
  };

  static int _diameterRange(double diameter) {
    if (diameter > 2.8 && diameter <= 5.6) return 0;
    if (diameter > 5.6 && diameter <= 11.2) return 1;
    if (diameter > 11.2 && diameter <= 22.4) return 2;
    if (diameter > 22.4 && diameter <= 45.0) return 3;
    if (diameter > 45.0 && diameter <= 90.0) return 4;
    if (diameter > 90.0 && diameter <= 180.0) return 5;
    throw UnsupportedError(
      'Диаметр $diameter мм отсутствует в таблице 8 ГОСТ 16093-2004.',
    );
  }

  static String groupFor({
    required double diameter,
    required double pitch,
    required double engagementLength,
  }) {
    if (!engagementLength.isFinite || engagementLength <= 0) {
      throw ArgumentError('Длина свинчивания должна быть больше 0 мм.');
    }

    final range = _diameterRange(diameter);
    final rows = _table[range]!;
    double? pitchKey;
    for (final key in rows.keys) {
      if ((key - pitch).abs() <= _epsilon) {
        pitchKey = key;
        break;
      }
    }

    final limits = pitchKey == null ? null : rows[pitchKey];
    if (limits == null) {
      throw UnsupportedError(
        'Нет строки для диаметра $diameter мм и шага $pitch мм '
        'в таблице 8 ГОСТ 16093-2004.',
      );
    }

    final sMax = limits[0];
    final nMax = limits[1];
    if (engagementLength <= sMax) return 'S';
    if (engagementLength <= nMax) return 'N';
    return 'L';
  }
}
