import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_gost_accuracy_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_crest_diameter_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_pitch_diameter_tables.dart';

void main() {
  group('Согласованность таблиц ГОСТ 16093-2004', () {
    test('таблица 3 одинакова в обоих источниках данных', () {
      expect(
        ThreadGostCrestDiameterTables.external,
        equals(ThreadGostAccuracyTables.externalMajorTolerance),
      );
    });

    test('таблица 4 одинакова в обоих источниках данных', () {
      expect(
        ThreadGostCrestDiameterTables.internal,
        equals(ThreadGostAccuracyTables.internalMinorTolerance),
      );
    });

    test('контрольное значение таблицы 3 для шага 1,25', () {
      expect(
        ThreadGostAccuracyTables.externalMajorToleranceFor(1.25, accuracy: 6),
        212,
      );
    });

    test('контрольное значение таблицы 4 для шага 1,25', () {
      expect(
        ThreadGostAccuracyTables.internalMinorToleranceFor(1.25, accuracy: 6),
        265,
      );
    });

    test('контрольное значение таблицы 5 для M8x1,25', () {
      expect(
        ThreadGostPitchDiameterTables.externalFor(
          diameterRange: 1,
          pitch: 1.25,
          accuracy: 6,
        ),
        118,
      );
    });

    test('контрольное значение таблицы 6 для M8x1,25', () {
      expect(
        ThreadGostPitchDiameterTables.internalFor(
          diameterRange: 1,
          pitch: 1.25,
          accuracy: 6,
        ),
        160,
      );
    });

    test('таблица 7 возвращает основные отклонения для шага 1,25', () {
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'd'), -95);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'e'), -63);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'f'), -42);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'g'), -28);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'h'), 0);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'E'), 63);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'F'), 42);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'G'), 28);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.25, 'H'), 0);
    });

    test('отсутствующее сочетание таблицы 7 не подменяется значением', () {
      expect(
        () => ThreadGostAccuracyTables.basicDeviationFor(0.25, 'E'),
        throwsUnsupportedError,
      );
    });
  });
}
