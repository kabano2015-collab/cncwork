import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_geometry_gost.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_tolerance_gost.dart';

void main() {
  group('ГОСТ 16093-2004: допуски резьбы', () {
    test('Внутренняя резьба M10x1.5 — 6H', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 10,
        pitch: 1.5,
        type: GostThreadType.internal,
      );

      final result = ThreadToleranceGost.calculate(geometry: geometry);

      expect(result.toleranceField, '6H');

      final d2 = result.diameters.firstWhere((item) => item.symbol == 'D2');

      final d1 = result.diameters.firstWhere((item) => item.symbol == 'D1');

      expect(d2.lowerDeviationMicrons, 0);
      expect(d2.upperDeviationMicrons, 180);

      expect(d1.lowerDeviationMicrons, 0);
      expect(d1.upperDeviationMicrons, 300);
    });

    test('Наружная резьба M10x1.5 — 6g', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 10,
        pitch: 1.5,
        type: GostThreadType.external,
      );

      final result = ThreadToleranceGost.calculate(geometry: geometry);

      expect(result.toleranceField, '6g');

      final d = result.diameters.firstWhere((item) => item.symbol == 'd');

      final d2 = result.diameters.firstWhere((item) => item.symbol == 'd2');

      expect(d.lowerDeviationMicrons, -268);
      expect(d.upperDeviationMicrons, -32);

      expect(d2.lowerDeviationMicrons, -164);
      expect(d2.upperDeviationMicrons, -32);
    });

    test('Неподдерживаемый размер выдаёт ошибку', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 12,
        pitch: 1.6,
        type: GostThreadType.internal,
      );

      expect(
        () => ThreadToleranceGost.calculate(geometry: geometry),
        throwsUnsupportedError,
      );
    });
  });
}
