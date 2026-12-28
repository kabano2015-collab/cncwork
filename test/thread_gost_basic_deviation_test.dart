import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_accuracy_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_geometry_gost.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_tolerance_gost.dart';

void main() {
  group('Таблица 7 ГОСТ 16093-2004', () {
    test('M8x1.25: отклонения g и G', () {
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'g'), -28);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'G'), 28);
    });

    test('отсутствующее сочетание возвращает UnsupportedError', () {
      expect(
        () => ThreadGostAccuracyTables.basicDeviationFor(0.2, 'd'),
        throwsUnsupportedError,
      );
    });

    test('наружная резьба h: верхнее отклонение равно нулю', () {
      final result = ThreadToleranceGost.calculate(
        geometry: GostThreadGeometry(
          nominalDiameter: 8,
          pitch: 1.25,
          type: GostThreadType.external,
        ),
        basicDeviationPosition: 'h',
      );
      expect(result.diameters.first.upperDeviationMicrons, 0);
    });

    test('внутренняя резьба G: нижнее отклонение положительное', () {
      final result = ThreadToleranceGost.calculate(
        geometry: GostThreadGeometry(
          nominalDiameter: 8,
          pitch: 1.25,
          type: GostThreadType.internal,
        ),
        basicDeviationPosition: 'G',
      );
      expect(result.diameters.first.lowerDeviationMicrons, 28);
    });
  });
}
