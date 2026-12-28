import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_geometry_gost.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_tolerance_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_tolerance_gost.dart';

void main() {
  group('ГОСТ 16093-2004: контрольные размеры 6H и 6g', () {
    test('M10 x 1.5, внутренняя резьба 6H', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 10,
        pitch: 1.5,
        type: GostThreadType.internal,
      );

      final result = ThreadToleranceGost.calculate(geometry: geometry);
      final d2 = result.diameters.firstWhere((item) => item.symbol == 'D2');
      final d1 = result.diameters.firstWhere((item) => item.symbol == 'D1');

      expect(result.toleranceField, '6H');
      expect(result.standard, 'ГОСТ 16093-2004');
      expect(d2.basicSize, closeTo(9.0257214205, 0.000001));
      expect(d2.lowerDeviationMicrons, 0);
      expect(d2.upperDeviationMicrons, 180);
      expect(d2.minimumSize, closeTo(9.0257214205, 0.000001));
      expect(d2.maximumSize, closeTo(9.2057214205, 0.000001));

      expect(d1.basicSize, closeTo(8.3762023675, 0.000001));
      expect(d1.lowerDeviationMicrons, 0);
      expect(d1.upperDeviationMicrons, 300);
      expect(d1.minimumSize, closeTo(8.3762023675, 0.000001));
      expect(d1.maximumSize, closeTo(8.6762023675, 0.000001));
    });

    test('M10 x 1.5, наружная резьба 6g', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 10,
        pitch: 1.5,
        type: GostThreadType.external,
      );

      final result = ThreadToleranceGost.calculate(geometry: geometry);
      final d = result.diameters.firstWhere((item) => item.symbol == 'd');
      final d2 = result.diameters.firstWhere((item) => item.symbol == 'd2');

      expect(result.toleranceField, '6g');
      expect(d.basicSize, 10);
      expect(d.lowerDeviationMicrons, -268);
      expect(d.upperDeviationMicrons, -32);
      expect(d.minimumSize, closeTo(9.732, 0.000001));
      expect(d.maximumSize, closeTo(9.968, 0.000001));

      expect(d2.basicSize, closeTo(9.0257214205, 0.000001));
      expect(d2.lowerDeviationMicrons, -164);
      expect(d2.upperDeviationMicrons, -32);
      expect(d2.minimumSize, closeTo(8.8617214205, 0.000001));
      expect(d2.maximumSize, closeTo(8.9937214205, 0.000001));
    });

    test('M6 x 1.0, внутренняя резьба 6H', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 6,
        pitch: 1.0,
        type: GostThreadType.internal,
      );

      final result = ThreadToleranceGost.calculate(geometry: geometry);
      final d2 = result.diameters.firstWhere((item) => item.symbol == 'D2');
      final d1 = result.diameters.firstWhere((item) => item.symbol == 'D1');

      expect(result.toleranceField, '6H');
      expect(d2.upperDeviationMicrons, 150);
      expect(d1.upperDeviationMicrons, 236);
      expect(d2.minimumSize, closeTo(5.350480947, 0.000001));
      expect(d2.maximumSize, closeTo(5.500480947, 0.000001));
      expect(d1.minimumSize, closeTo(4.917468245, 0.000001));
      expect(d1.maximumSize, closeTo(5.153468245, 0.000001));
    });

    test('M12 x 1.75, наружная резьба 6g', () {
      const geometry = GostThreadGeometry(
        nominalDiameter: 12,
        pitch: 1.75,
        type: GostThreadType.external,
      );

      final result = ThreadToleranceGost.calculate(geometry: geometry);
      final d = result.diameters.firstWhere((item) => item.symbol == 'd');
      final d2 = result.diameters.firstWhere((item) => item.symbol == 'd2');

      expect(result.toleranceField, '6g');
      expect(d.lowerDeviationMicrons, -299);
      expect(d.upperDeviationMicrons, -34);
      expect(d.minimumSize, closeTo(11.701, 0.000001));
      expect(d.maximumSize, closeTo(11.966, 0.000001));

      expect(d2.lowerDeviationMicrons, -184);
      expect(d2.upperDeviationMicrons, -34);
      expect(d2.minimumSize, closeTo(10.67934165725, 0.000001));
      expect(d2.maximumSize, closeTo(10.82934165725, 0.000001));
    });
  });

  group('ГОСТ 16093-2004: доступность всех записей таблиц', () {
    test('Каждая запись таблицы 3 доступна через метод поиска', () {
      for (final entry
          in ThreadGostToleranceTables.externalMajorTolerance.entries) {
        expect(
          ThreadGostToleranceTables.externalMajorToleranceFor(entry.key),
          entry.value,
          reason: 'Шаг ${entry.key}, таблица 3',
        );
      }
    });

    test('Каждая запись таблицы 4 доступна через метод поиска', () {
      for (final entry
          in ThreadGostToleranceTables.internalMinorTolerance.entries) {
        expect(
          ThreadGostToleranceTables.internalMinorToleranceFor(entry.key),
          entry.value,
          reason: 'Шаг ${entry.key}, таблица 4',
        );
      }
    });

    test('Каждая запись таблицы 5 доступна через метод поиска', () {
      const representativeDiameters = <int, double>{
        0: 4,
        1: 8,
        2: 16,
        3: 30,
        4: 60,
        5: 100,
      };

      for (final rangeEntry
          in ThreadGostToleranceTables.externalPitchTolerance.entries) {
        final diameter = representativeDiameters[rangeEntry.key]!;

        for (final pitchEntry in rangeEntry.value.entries) {
          expect(
            ThreadGostToleranceTables.externalPitchToleranceFor(
              diameter,
              pitchEntry.key,
            ),
            pitchEntry.value,
            reason:
                'Диапазон ${rangeEntry.key}, M$diameter x ${pitchEntry.key}, таблица 5',
          );
        }
      }
    });

    test('Каждая запись таблицы 6 доступна через метод поиска', () {
      const representativeDiameters = <int, double>{
        0: 4,
        1: 8,
        2: 16,
        3: 30,
        4: 60,
        5: 100,
      };

      for (final rangeEntry
          in ThreadGostToleranceTables.internalPitchTolerance.entries) {
        final diameter = representativeDiameters[rangeEntry.key]!;

        for (final pitchEntry in rangeEntry.value.entries) {
          expect(
            ThreadGostToleranceTables.internalPitchToleranceFor(
              diameter,
              pitchEntry.key,
            ),
            pitchEntry.value,
            reason:
                'Диапазон ${rangeEntry.key}, M$diameter x ${pitchEntry.key}, таблица 6',
          );
        }
      }
    });

    test('Каждая запись таблицы 7 доступна через метод поиска', () {
      for (final entry
          in ThreadGostToleranceTables.externalGDeviation.entries) {
        expect(
          ThreadGostToleranceTables.externalGDeviationFor(entry.key),
          entry.value,
          reason: 'Шаг ${entry.key}, таблица 7',
        );
      }
    });
  });
}
