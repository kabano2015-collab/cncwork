import 'dart:math';

enum MillingToolType { endMill, faceMill, diskMill }

class SpindleLimitPoint {
  final double rpm;
  final double maxPowerKw;
  final double maxTorqueNm;

  const SpindleLimitPoint({
    required this.rpm,
    required this.maxPowerKw,
    required this.maxTorqueNm,
  });
}

class MillingInput {
  final double toolDiameter;
  final int teeth;
  final double cuttingSpeed;
  final double feedPerTooth;
  final double axialDepth;
  final double radialWidth;
  final double machiningLength;
  final double specificCuttingForce;
  final double maxFeedRate;
  // Совместимость со старым тестом/версией калькулятора.
  // В новом интерфейсе используются spindleCurve и maxFeedRate.
  final double? maxSpindleRpm;
  final double? maxPowerKw;
  final double? maxTorqueNm;
  final double toolOverhang;
  final MillingToolType toolType;
  final List<SpindleLimitPoint> spindleCurve;

  const MillingInput({
    required this.toolDiameter,
    required this.teeth,
    required this.cuttingSpeed,
    required this.feedPerTooth,
    required this.axialDepth,
    required this.radialWidth,
    this.machiningLength = 0,
    this.specificCuttingForce = 0,
    this.maxFeedRate = double.infinity,
    this.maxSpindleRpm,
    this.maxPowerKw,
    this.maxTorqueNm,
    this.toolOverhang = 0,
    this.toolType = MillingToolType.endMill,
    this.spindleCurve = const [],
  });
}

class MillingResult {
  final double requestedSpindleRpm;
  final double requestedFeedPerMinute;
  final double spindleRpm;
  final double feedRate;
  final double feedPerMinute;
  final double actualCuttingSpeed;
  final double materialRemovalRate;
  final double? estimatedTimeMinutes;
  final double? cuttingPowerKw;
  final double? torqueNm;
  final double maxPowerAvailableKw;
  final double maxTorqueAvailableNm;
  final double chipThicknessMax;
  final double radialEngagementRatio;
  final double axialEngagementRatio;
  final double stabilityIndex;
  final String stabilityLabel;
  final List<String> warnings;
  final List<String> appliedLimits;

  const MillingResult({
    required this.requestedSpindleRpm,
    required this.requestedFeedPerMinute,
    required this.spindleRpm,
    required this.feedRate,
    required this.feedPerMinute,
    required this.actualCuttingSpeed,
    required this.materialRemovalRate,
    required this.estimatedTimeMinutes,
    required this.cuttingPowerKw,
    required this.torqueNm,
    required this.maxPowerAvailableKw,
    required this.maxTorqueAvailableNm,
    required this.chipThicknessMax,
    required this.radialEngagementRatio,
    required this.axialEngagementRatio,
    required this.stabilityIndex,
    required this.stabilityLabel,
    required this.warnings,
    required this.appliedLimits,
  });
}

class MillingCalculator {
  static MillingResult calculate(MillingInput input) {
    _validate(input);

    final requestedRpm = 1000 * input.cuttingSpeed / (pi * input.toolDiameter);
    final requestedFeed = input.feedPerTooth * input.teeth * requestedRpm;
    var rpm = requestedRpm;
    var feed = min(requestedFeed, input.maxFeedRate);
    final limits = <String>[];
    final warnings = <String>[];

    if (feed < requestedFeed) {
      limits.add('Подача ограничена максимальной подачей осей.');
    }

    final sortedCurve = [...input.spindleCurve]
      ..sort((a, b) => a.rpm.compareTo(b.rpm));

    if (input.maxSpindleRpm != null && rpm > input.maxSpindleRpm!) {
      rpm = input.maxSpindleRpm!;
      feed = min(feed, input.feedPerTooth * input.teeth * rpm);
      limits.add(
        'Обороты ограничены до ${_fmt(rpm)} об/мин (совместимый старый параметр).',
      );
    }

    if (sortedCurve.isNotEmpty) {
      final curveMaxRpm = sortedCurve.last.rpm;
      if (rpm > curveMaxRpm) {
        rpm = curveMaxRpm;
        feed = min(feed, input.feedPerTooth * input.teeth * rpm);
        limits.add(
          'Обороты ограничены до ${_fmt(rpm)} об/мин по кривой шпинделя.',
        );
      }
    }

    final curveLimits = _limitsAt(sortedCurve, rpm);
    final available = (
      powerKw: input.maxPowerKw == null
          ? curveLimits.powerKw
          : min(curveLimits.powerKw, input.maxPowerKw!),
      torqueNm: input.maxTorqueNm == null
          ? curveLimits.torqueNm
          : min(curveLimits.torqueNm, input.maxTorqueNm!),
    );

    double? powerAt(double feedRate) {
      if (input.specificCuttingForce <= 0) return null;
      final qMm3Min = input.axialDepth * input.radialWidth * feedRate;
      return qMm3Min * input.specificCuttingForce / 60000000;
    }

    double? torqueAt(double feedRate, double spindleRpm) {
      final power = powerAt(feedRate);
      if (power == null || spindleRpm <= 0) return null;
      return 9550 * power / spindleRpm;
    }

    // При kc известной автоматически ограничиваем подачу по доступной
    // мощности и моменту в текущей точке кривой шпинделя.
    if ((sortedCurve.isNotEmpty ||
            input.maxPowerKw != null ||
            input.maxTorqueNm != null) &&
        input.specificCuttingForce > 0) {
      final p = powerAt(feed)!;
      final t = torqueAt(feed, rpm)!;
      var factor = 1.0;
      if (p > available.powerKw && p > 0) {
        factor = min(factor, available.powerKw / p);
        limits.add('Подача снижена по доступной мощности шпинделя.');
      }
      if (t > available.torqueNm && t > 0) {
        factor = min(factor, available.torqueNm / t);
        limits.add('Подача снижена по доступному крутящему моменту.');
      }
      if (factor < 1) feed *= factor;
    } else if ((sortedCurve.isNotEmpty ||
            input.maxPowerKw != null ||
            input.maxTorqueNm != null) &&
        input.specificCuttingForce <= 0) {
      warnings.add('Мощность и момент не проверены: укажи kc для материала.');
    }

    final actualVc = pi * input.toolDiameter * rpm / 1000;
    final q = input.axialDepth * input.radialWidth * feed / 1000;
    final time = input.machiningLength > 0
        ? input.machiningLength / feed
        : null;
    final power = powerAt(feed);
    final torque = torqueAt(feed, rpm);
    final fzActual = feed / (input.teeth * rpm);

    // Максимальная толщина стружки для периферийного фрезерования.
    // Для ae >= D/2 коэффициент принят равным 1 (полное зацепление/более).
    final aeRatio = (input.radialWidth / input.toolDiameter).clamp(0.0, 1.0);
    final chipFactor = input.radialWidth < input.toolDiameter / 2
        ? sqrt(max(0.0, 1 - pow(1 - 2 * aeRatio, 2)))
        : 1.0;
    final hMax = fzActual * chipFactor;

    final radialRatio = input.radialWidth / input.toolDiameter;
    final axialRatio = input.axialDepth / input.toolDiameter;

    // Эвристический индикатор, не физическая модель вибраций/устойчивости.
    var stability = 100.0;
    if (radialRatio > 0.5) stability -= (radialRatio - 0.5) * 35;
    if (axialRatio > 1.0) stability -= (axialRatio - 1.0) * 18;
    final overhangRatio = input.toolOverhang > 0
        ? input.toolOverhang / input.toolDiameter
        : 0.0;
    if (overhangRatio > 3) stability -= (overhangRatio - 3) * 12;
    if (input.toolType == MillingToolType.diskMill) stability += 3;
    stability = stability.clamp(0.0, 100.0);

    final stabilityLabel = stability >= 75
        ? 'Условно благоприятный'
        : stability >= 50
        ? 'Повышенная нагрузка'
        : 'Высокий риск вибраций';

    if (radialRatio > 0.5) {
      warnings.add(
        'Большое радиальное зацепление: повышенная нагрузка на инструмент.',
      );
    }
    if (axialRatio > 1) {
      warnings.add('Глубина ap превышает диаметр фрезы.');
    }
    if (overhangRatio > 3) {
      warnings.add('Большой вылет инструмента относительно диаметра.');
    }
    if (hMax > input.feedPerTooth * 0.9 &&
        input.radialWidth < input.toolDiameter / 2) {
      warnings.add(
        'Проверь нагрузку на зуб и возможность корректировки подачи с учётом утонения стружки.',
      );
    }
    if (input.toolType == MillingToolType.diskMill &&
        input.axialDepth > input.toolDiameter) {
      warnings.add(
        'Для дисковой фрезы проверь ширину/глубину зацепления по каталогу инструмента.',
      );
    }

    return MillingResult(
      requestedSpindleRpm: requestedRpm,
      requestedFeedPerMinute: requestedFeed,
      spindleRpm: rpm,
      feedRate: fzActual,
      feedPerMinute: feed,
      actualCuttingSpeed: actualVc,
      materialRemovalRate: q,
      estimatedTimeMinutes: time,
      cuttingPowerKw: power,
      torqueNm: torque,
      maxPowerAvailableKw: available.powerKw,
      maxTorqueAvailableNm: available.torqueNm,
      chipThicknessMax: hMax,
      radialEngagementRatio: radialRatio,
      axialEngagementRatio: axialRatio,
      stabilityIndex: stability,
      stabilityLabel: stabilityLabel,
      warnings: List.unmodifiable(warnings),
      appliedLimits: List.unmodifiable(limits),
    );
  }

  static ({double powerKw, double torqueNm}) _limitsAt(
    List<SpindleLimitPoint> curve,
    double rpm,
  ) {
    if (curve.isEmpty) {
      return (powerKw: double.infinity, torqueNm: double.infinity);
    }
    if (rpm <= curve.first.rpm) {
      return (
        powerKw: curve.first.maxPowerKw,
        torqueNm: curve.first.maxTorqueNm,
      );
    }
    if (rpm >= curve.last.rpm) {
      return (powerKw: curve.last.maxPowerKw, torqueNm: curve.last.maxTorqueNm);
    }
    for (var i = 0; i < curve.length - 1; i++) {
      final a = curve[i];
      final b = curve[i + 1];
      if (rpm >= a.rpm && rpm <= b.rpm) {
        final k = (rpm - a.rpm) / (b.rpm - a.rpm);
        return (
          powerKw: a.maxPowerKw + (b.maxPowerKw - a.maxPowerKw) * k,
          torqueNm: a.maxTorqueNm + (b.maxTorqueNm - a.maxTorqueNm) * k,
        );
      }
    }
    return (powerKw: curve.last.maxPowerKw, torqueNm: curve.last.maxTorqueNm);
  }

  static void _validate(MillingInput input) {
    if (!input.toolDiameter.isFinite || input.toolDiameter <= 0) {
      throw ArgumentError('Диаметр фрезы должен быть больше нуля.');
    }
    if (input.teeth < 1) {
      throw ArgumentError('Количество зубьев должно быть не меньше 1.');
    }
    final values = [
      input.cuttingSpeed,
      input.feedPerTooth,
      input.axialDepth,
      input.radialWidth,
      input.machiningLength,
      input.specificCuttingForce,
      input.toolOverhang,
    ];
    if (values.any((v) => !v.isFinite || v < 0)) {
      throw ArgumentError(
        'Параметры должны быть конечными и неотрицательными.',
      );
    }
    if (input.cuttingSpeed <= 0 ||
        input.feedPerTooth <= 0 ||
        input.axialDepth <= 0 ||
        input.radialWidth <= 0) {
      throw ArgumentError('Vc, fz, ap и ae должны быть больше нуля.');
    }
    if (input.maxFeedRate <= 0) {
      throw ArgumentError('Максимальная подача должна быть больше нуля.');
    }
    if (input.maxSpindleRpm != null &&
        (!input.maxSpindleRpm!.isFinite || input.maxSpindleRpm! <= 0)) {
      throw ArgumentError('Максимальные обороты должны быть больше нуля.');
    }
    if (input.maxPowerKw != null &&
        (!input.maxPowerKw!.isFinite || input.maxPowerKw! <= 0)) {
      throw ArgumentError('Максимальная мощность должна быть больше нуля.');
    }
    if (input.maxTorqueNm != null &&
        (!input.maxTorqueNm!.isFinite || input.maxTorqueNm! <= 0)) {
      throw ArgumentError('Максимальный момент должен быть больше нуля.');
    }
    for (final point in input.spindleCurve) {
      if (!point.rpm.isFinite ||
          point.rpm <= 0 ||
          !point.maxPowerKw.isFinite ||
          point.maxPowerKw <= 0 ||
          !point.maxTorqueNm.isFinite ||
          point.maxTorqueNm <= 0) {
        throw ArgumentError(
          'Точки характеристики шпинделя должны быть больше нуля.',
        );
      }
    }
    final sorted = [...input.spindleCurve]
      ..sort((a, b) => a.rpm.compareTo(b.rpm));
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].rpm == sorted[i - 1].rpm) {
        throw ArgumentError(
          'Обороты в характеристике шпинделя не должны повторяться.',
        );
      }
    }
  }

  static String _fmt(double value) =>
      value.toStringAsFixed(0).replaceAll('.', ',');
}
