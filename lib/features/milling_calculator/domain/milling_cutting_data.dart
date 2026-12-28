/// Стартовые ориентиры для подбора режимов фрезерования.
///
/// Это НЕ таблица конкретного производителя инструмента.
/// Значения намеренно консервативные и должны быть сверены с каталогом
/// производителя фрезы, геометрией, покрытием, вылетом, СОЖ и жёсткостью системы.
enum MillingToolMaterial { carbide, hss }

enum WorkpieceMaterial {
  structuralSteel,
  alloySteel,
  stainlessSteel,
  aluminum,
  titanium,
}

class CuttingRecommendation {
  final double vcMin;
  final double vcMax;
  final double fzMin;
  final double fzMax;

  const CuttingRecommendation({
    required this.vcMin,
    required this.vcMax,
    required this.fzMin,
    required this.fzMax,
  });

  double get startingVc => vcMin + (vcMax - vcMin) * 0.25;
  double get startingFz => fzMin + (fzMax - fzMin) * 0.25;
}

class MillingCuttingData {
  static const Map<WorkpieceMaterial, String> materialLabels = {
    WorkpieceMaterial.structuralSteel: 'Конструкционная сталь',
    WorkpieceMaterial.alloySteel: 'Легированная сталь',
    WorkpieceMaterial.stainlessSteel: 'Нержавеющая сталь',
    WorkpieceMaterial.aluminum: 'Алюминий и алюминиевые сплавы',
    WorkpieceMaterial.titanium: 'Титановые сплавы (ВТ6 / ВТ20)',
  };

  static const Map<MillingToolMaterial, String> toolLabels = {
    MillingToolMaterial.carbide: 'Твёрдый сплав',
    MillingToolMaterial.hss: 'Быстрорежущая сталь (HSS)',
  };

  static CuttingRecommendation recommendation({
    required MillingToolMaterial tool,
    required WorkpieceMaterial workpiece,
    required double diameter,
  }) {
    if (!diameter.isFinite || diameter <= 0) {
      throw ArgumentError('Диаметр фрезы должен быть больше нуля.');
    }

    final carbide = tool == MillingToolMaterial.carbide;
    final vc = switch ((tool, workpiece)) {
      (MillingToolMaterial.carbide, WorkpieceMaterial.structuralSteel) => (
        100.0,
        180.0,
      ),
      (MillingToolMaterial.carbide, WorkpieceMaterial.alloySteel) => (
        70.0,
        130.0,
      ),
      (MillingToolMaterial.carbide, WorkpieceMaterial.stainlessSteel) => (
        50.0,
        90.0,
      ),
      (MillingToolMaterial.carbide, WorkpieceMaterial.aluminum) => (
        200.0,
        400.0,
      ),
      (MillingToolMaterial.carbide, WorkpieceMaterial.titanium) => (25.0, 45.0),
      (MillingToolMaterial.hss, WorkpieceMaterial.structuralSteel) => (
        20.0,
        30.0,
      ),
      (MillingToolMaterial.hss, WorkpieceMaterial.alloySteel) => (12.0, 20.0),
      (MillingToolMaterial.hss, WorkpieceMaterial.stainlessSteel) => (
        8.0,
        15.0,
      ),
      (MillingToolMaterial.hss, WorkpieceMaterial.aluminum) => (50.0, 100.0),
      (MillingToolMaterial.hss, WorkpieceMaterial.titanium) => (5.0, 10.0),
    };

    final fz = _feedRange(diameter, carbide: carbide);

    return CuttingRecommendation(
      vcMin: vc.$1,
      vcMax: vc.$2,
      fzMin: fz.$1,
      fzMax: fz.$2,
    );
  }

  static (double, double) _feedRange(double diameter, {required bool carbide}) {
    if (carbide) {
      if (diameter <= 6) return (0.01, 0.025);
      if (diameter <= 12) return (0.02, 0.05);
      if (diameter <= 20) return (0.04, 0.08);
      return (0.06, 0.12);
    } else {
      if (diameter <= 6) return (0.005, 0.015);
      if (diameter <= 12) return (0.01, 0.03);
      if (diameter <= 20) return (0.02, 0.05);
      return (0.03, 0.07);
    }
  }
}
