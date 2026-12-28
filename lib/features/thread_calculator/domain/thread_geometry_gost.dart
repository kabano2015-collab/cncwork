enum GostThreadType { internal, external }

class GostThreadGeometry {
  final double nominalDiameter;
  final double pitch;
  final GostThreadType type;

  const GostThreadGeometry({
    required this.nominalDiameter,
    required this.pitch,
    required this.type,
  });

  double get pitchDiameter => nominalDiameter - 0.649519053 * pitch;

  double get minorDiameter => nominalDiameter - 1.082531755 * pitch;

  double get externalRootDiameter => nominalDiameter - 1.226869322 * pitch;

  String get toleranceField => type == GostThreadType.internal ? '6H' : '6g';

  bool get isValid {
    return nominalDiameter >= 3 &&
        nominalDiameter <= 100 &&
        pitch > 0 &&
        pitch < nominalDiameter &&
        pitchDiameter > 0 &&
        minorDiameter > 0;
  }

  Map<String, double> get basicDimensions {
    if (!isValid) {
      throw ArgumentError('Недопустимый диаметр или шаг резьбы');
    }

    return {
      'nominalDiameter': nominalDiameter,
      'pitchDiameter': pitchDiameter,
      'minorDiameter': minorDiameter,
      if (type == GostThreadType.external)
        'externalRootDiameter': externalRootDiameter,
    };
  }
}

class GostThreadToleranceResult {
  final String toleranceField;

  // Средний диаметр
  final double pitchDiameterBasic;
  final double pitchDiameterMin;
  final double pitchDiameterMax;

  // Диаметр выступов
  final double minorDiameterBasic;
  final double minorDiameterMin;
  final double minorDiameterMax;

  // Отклонения в микронах
  final double pitchDiameterLowerDeviation;
  final double pitchDiameterUpperDeviation;
  final double minorDiameterLowerDeviation;
  final double minorDiameterUpperDeviation;

  const GostThreadToleranceResult({
    required this.toleranceField,
    required this.pitchDiameterBasic,
    required this.pitchDiameterMin,
    required this.pitchDiameterMax,
    required this.minorDiameterBasic,
    required this.minorDiameterMin,
    required this.minorDiameterMax,
    required this.pitchDiameterLowerDeviation,
    required this.pitchDiameterUpperDeviation,
    required this.minorDiameterLowerDeviation,
    required this.minorDiameterUpperDeviation,
  });
}
