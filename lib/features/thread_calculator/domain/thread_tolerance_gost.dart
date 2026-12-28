import 'thread_geometry_gost.dart';
import 'thread_gost_tolerance_tables.dart';
import 'thread_gost_pitch_diameter_tables.dart';
import 'thread_gost_crest_diameter_tables.dart';
import 'thread_gost_accuracy_tables.dart';

/// Предельные отклонения отдельного диаметра. Все значения — в микрометрах.
class ThreadDiameterLimits {
  final String symbol;
  final double basicSize;
  final double lowerDeviationMicrons;
  final double upperDeviationMicrons;

  const ThreadDiameterLimits({
    required this.symbol,
    required this.basicSize,
    required this.lowerDeviationMicrons,
    required this.upperDeviationMicrons,
  });

  double get minimumSize => basicSize + lowerDeviationMicrons / 1000;
  double get maximumSize => basicSize + upperDeviationMicrons / 1000;
  double get toleranceMicrons => upperDeviationMicrons - lowerDeviationMicrons;
}

/// Результат расчёта допусков резьбы.
class ThreadToleranceResult {
  final String toleranceField;
  final String standard;
  final String engagementLengthGroup;
  final List<ThreadDiameterLimits> diameters;

  const ThreadToleranceResult({
    required this.toleranceField,
    required this.standard,
    required this.engagementLengthGroup,
    required this.diameters,
  });
}

/// Расчёт табличных допусков по ГОСТ 16093-2004.
///
/// Важно: класс точности среднего диаметра и диаметра выступов задаётся
/// независимо. Основное отклонение берётся из таблицы 7.
/// Отсутствующие сочетания не интерполируются.
class ThreadToleranceGost {
  static const String standard = 'ГОСТ 16093-2004';

  static ThreadToleranceResult calculate({
    required GostThreadGeometry geometry,
    int pitchDiameterAccuracy = 6,
    int crestDiameterAccuracy = 6,
    String engagementLengthGroup = 'N',
    String? basicDeviationPosition,
  }) {
    if (!geometry.isValid) {
      throw ArgumentError('Недопустимая геометрия резьбы');
    }

    if (!const {'S', 'N', 'L'}.contains(engagementLengthGroup)) {
      throw ArgumentError.value(
        engagementLengthGroup,
        'engagementLengthGroup',
        'Допустимые группы: S, N, L',
      );
    }

    final isInternal = geometry.type == GostThreadType.internal;
    final diameter = geometry.nominalDiameter;
    final pitch = geometry.pitch;
    final diameterRange = ThreadGostToleranceTables.diameterRange(diameter);
    final position = basicDeviationPosition ?? (isInternal ? 'H' : 'g');

    final validPositions = isInternal
        ? const {'E', 'F', 'G', 'H'}
        : const {'d', 'e', 'f', 'g', 'h'};

    if (!validPositions.contains(position)) {
      throw ArgumentError(
        'Положение "$position" не подходит для '
        '${isInternal ? 'внутренней' : 'наружной'} резьбы.',
      );
    }

    // Значение таблицы 7 задано в микрометрах.
    final basicDeviation = ThreadGostAccuracyTables.basicDeviationFor(
      pitch,
      position,
    );

    if (isInternal) {
      final pitchTolerance = ThreadGostPitchDiameterTables.internalFor(
        diameterRange: diameterRange,
        pitch: pitch,
        accuracy: pitchDiameterAccuracy,
      );
      final minorTolerance = ThreadGostCrestDiameterTables.internalFor(
        pitch: pitch,
        accuracy: crestDiameterAccuracy,
      );

      final pitchField = '$pitchDiameterAccuracy$position';
      final crestField = '$crestDiameterAccuracy$position';
      final field = pitchDiameterAccuracy == crestDiameterAccuracy
          ? pitchField
          : '$pitchField/$crestField';

      return ThreadToleranceResult(
        toleranceField: field,
        standard: standard,
        engagementLengthGroup: engagementLengthGroup,
        diameters: [
          ThreadDiameterLimits(
            symbol: 'D2',
            basicSize: geometry.pitchDiameter,
            lowerDeviationMicrons: basicDeviation.toDouble(),
            upperDeviationMicrons: (basicDeviation + pitchTolerance).toDouble(),
          ),
          ThreadDiameterLimits(
            symbol: 'D1',
            basicSize: geometry.minorDiameter,
            lowerDeviationMicrons: basicDeviation.toDouble(),
            upperDeviationMicrons: (basicDeviation + minorTolerance).toDouble(),
          ),
        ],
      );
    }

    final pitchTolerance = ThreadGostPitchDiameterTables.externalFor(
      diameterRange: diameterRange,
      pitch: pitch,
      accuracy: pitchDiameterAccuracy,
    );
    final majorTolerance = ThreadGostCrestDiameterTables.externalFor(
      pitch: pitch,
      accuracy: crestDiameterAccuracy,
    );

    final pitchField = '$pitchDiameterAccuracy$position';
    final crestField = '$crestDiameterAccuracy$position';
    final field = pitchDiameterAccuracy == crestDiameterAccuracy
        ? pitchField
        : '$pitchField/$crestField';

    return ThreadToleranceResult(
      toleranceField: field,
      standard: standard,
      engagementLengthGroup: engagementLengthGroup,
      diameters: [
        ThreadDiameterLimits(
          symbol: 'd',
          basicSize: diameter,
          lowerDeviationMicrons: (basicDeviation - majorTolerance).toDouble(),
          upperDeviationMicrons: basicDeviation.toDouble(),
        ),
        ThreadDiameterLimits(
          symbol: 'd2',
          basicSize: geometry.pitchDiameter,
          lowerDeviationMicrons: (basicDeviation - pitchTolerance).toDouble(),
          upperDeviationMicrons: basicDeviation.toDouble(),
        ),
      ],
    );
  }
}
