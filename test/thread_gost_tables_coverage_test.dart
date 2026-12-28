import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_standard_data.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_tolerance_tables.dart';

void main() {
  group('ГОСТ 16093-2004 — покрытие таблиц M3-M100', () {
    test('Проверка всех стандартных сочетаний диаметров и шагов', () {
      final missing = <String>[];

      for (final diameter in ThreadStandardData.diameters) {
        for (final pitch in ThreadStandardData.pitchesFor(diameter)) {
          // Внутренняя резьба 6H
          try {
            ThreadGostToleranceTables.internalPitchToleranceFor(
              diameter,
              pitch,
            );

            ThreadGostToleranceTables.internalMinorToleranceFor(pitch);
          } on UnsupportedError catch (e) {
            missing.add('Внутренняя M$diameter x $pitch: $e');
          }

          // Наружная резьба 6g
          try {
            ThreadGostToleranceTables.externalPitchToleranceFor(
              diameter,
              pitch,
            );

            ThreadGostToleranceTables.externalMajorToleranceFor(pitch);

            ThreadGostToleranceTables.externalGDeviationFor(pitch);
          } on UnsupportedError catch (e) {
            missing.add('Наружная M$diameter x $pitch: $e');
          }
        }
      }

      expect(
        missing,
        isEmpty,
        reason: 'Не хватает табличных значений:\n${missing.join('\n')}',
      );
    });
  });
}
