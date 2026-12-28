/// Диаметры и шаги метрической резьбы общего назначения.
/// Источник: ГОСТ 8724-2002, таблица 1.
///
/// В каждом списке шаги расположены в порядке стандарта:
/// сначала крупный шаг (если он предусмотрен), затем мелкие шаги.
/// Для M5.5 и некоторых других размеров крупный шаг не установлен.
class ThreadStandardData {
  static const double _epsilon = 0.000001;

  static final Map<double, List<double>> pitchesByDiameter = {
    3: [0.5, 0.35],
    3.5: [0.6, 0.35],
    4: [0.7, 0.5],
    4.5: [0.75, 0.5],
    5: [0.8, 0.5],
    5.5: [0.5],
    6: [1.0, 0.75, 0.5],
    7: [1.0, 0.75, 0.5],
    8: [1.25, 1.0, 0.75, 0.5],
    9: [1.25, 1.0, 0.75, 0.5],
    10: [1.5, 1.25, 1.0, 0.75, 0.5],
    11: [1.5, 1.0, 0.75, 0.5],
    12: [1.75, 1.5, 1.25, 1.0, 0.75, 0.5],
    14: [2.0, 1.5, 1.25, 1.0, 0.75, 0.5],
    15: [1.5, 1.0],
    16: [2.0, 1.5, 1.0, 0.75, 0.5],
    17: [1.5, 1.0],
    18: [2.5, 2.0, 1.5, 1.0, 0.75, 0.5],
    20: [2.5, 2.0, 1.5, 1.0, 0.75, 0.5],
    22: [2.5, 2.0, 1.5, 1.0, 0.75, 0.5],
    24: [3.0, 2.0, 1.5, 1.0, 0.75],
    25: [2.0, 1.5, 1.0],
    26: [1.5],
    27: [3.0, 2.0, 1.5, 1.0, 0.75],
    28: [2.0, 1.5, 1.0],
    30: [3.5, 3.0, 2.0, 1.5, 1.0, 0.75],
    32: [2.0, 1.5],
    33: [3.5, 3.0, 2.0, 1.5, 1.0, 0.75],
    35: [1.5],
    36: [4.0, 3.0, 2.0, 1.5, 1.0],
    38: [1.5],
    39: [4.0, 3.0, 2.0, 1.5, 1.0],
    40: [3.0, 2.0, 1.5],
    42: [4.5, 4.0, 3.0, 2.0, 1.5, 1.0],
    45: [4.5, 4.0, 3.0, 2.0, 1.5, 1.0],
    48: [5.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    50: [3.0, 2.0, 1.5],
    52: [5.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    55: [4.0, 3.0, 2.0, 1.5],
    56: [5.5, 4.0, 3.0, 2.0, 1.5, 1.0],
    58: [4.0, 3.0, 2.0, 1.5],
    60: [5.5, 4.0, 3.0, 2.0, 1.5, 1.0],
    62: [4.0, 3.0, 2.0, 1.5],
    64: [6.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    65: [4.0, 3.0, 2.0, 1.5],
    68: [6.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    70: [6.0, 4.0, 3.0, 2.0, 1.5],
    72: [6.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    75: [4.0, 3.0, 2.0, 1.5],
    76: [6.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    78: [2.0],
    80: [6.0, 4.0, 3.0, 2.0, 1.5, 1.0],
    82: [2.0],
    85: [6.0, 4.0, 3.0, 2.0, 1.5],
    90: [6.0, 4.0, 3.0, 2.0, 1.5],
    95: [6.0, 4.0, 3.0, 2.0, 1.5],
    100: [6.0, 4.0, 3.0, 2.0, 1.5],
  };

  /// Сочетания, отмеченные как нежелательные в исходном каталоге проекта.
  /// Перед использованием в производстве сверить отметки с таблицей ГОСТ.
  static const Set<String> discouragedCombinations = {'30x3.0', '33x3.0'};

  static List<double> get diameters {
    final result = pitchesByDiameter.keys.toList()..sort();
    return result;
  }

  /// Возвращает шаги в исходном порядке: крупный, затем мелкие.
  /// Поиск диаметра выполняется с допуском, а не точным сравнением double.
  static List<double> pitchesFor(double diameter) {
    for (final entry in pitchesByDiameter.entries) {
      if ((entry.key - diameter).abs() <= _epsilon) {
        return List<double>.unmodifiable(entry.value);
      }
    }
    return const <double>[];
  }

  static bool isSupported(double diameter, double pitch) {
    return pitchesFor(diameter)
        .any((value) => (value - pitch).abs() <= _epsilon);
  }

  static bool isDiscouraged(double diameter, double pitch) {
    for (final combination in discouragedCombinations) {
      final parts = combination.split('x');
      if (parts.length != 2) continue;

      final storedDiameter = double.tryParse(parts[0]);
      final storedPitch = double.tryParse(parts[1]);

      if (storedDiameter != null &&
          storedPitch != null &&
          (storedDiameter - diameter).abs() <= _epsilon &&
          (storedPitch - pitch).abs() <= _epsilon) {
        return true;
      }
    }
    return false;
  }

  /// Форматирует число без лишних нулей: 1.50 -> 1.5; 0.50 -> 0.5.
  static String _formatNumber(double value) {
    return value
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// Возвращает обозначение с шагом, например M10 × 1.5.
  /// Шаг оставлен в обозначении явно, чтобы не скрывать выбор мелкого шага.
  static String threadName(double diameter, double pitch) {
    return 'M${_formatNumber(diameter)} × ${_formatNumber(pitch)}';
  }

  /// Проверяет внутреннюю целостность каталога.
  /// Возвращает список ошибок; пустой список означает, что структура корректна.
  static List<String> validateCatalog() {
    final errors = <String>[];

    for (final entry in pitchesByDiameter.entries) {
      if (!entry.key.isFinite || entry.key <= 0) {
        errors.add('Недопустимый диаметр: ${entry.key}');
      }

      if (entry.value.isEmpty) {
        errors.add('Для диаметра M${entry.key} не задан ни один шаг.');
      }

      final seen = <double>[];
      for (final pitch in entry.value) {
        if (!pitch.isFinite || pitch <= 0 || pitch >= entry.key) {
          errors.add('Недопустимый шаг $pitch для M${entry.key}.');
        }

        if (seen.any((value) => (value - pitch).abs() <= _epsilon)) {
          errors.add('Повтор шага $pitch для M${entry.key}.');
        }
        seen.add(pitch);
      }
    }

    return errors;
  }
}
