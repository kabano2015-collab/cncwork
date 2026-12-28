import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_calculator.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_accuracy_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_crest_diameter_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_pitch_diameter_tables.dart';

void main() {
  group('Отчёт покрытия таблиц ГОСТ 16093-2004', () {
    test('покрытие таблиц 3–7 в текущих данных проекта', () {
      final table3 = ThreadGostAccuracyTables.externalMajorTolerance;
      final table4 = ThreadGostAccuracyTables.internalMinorTolerance;
      final table5 = ThreadGostPitchDiameterTables.external;
      final table6 = ThreadGostPitchDiameterTables.internal;
      final table7 = ThreadGostAccuracyTables.basicDeviations;
      final standardThreads = ThreadCalculator.standardThreads;

      int countCells<K1, K2>(Map<K1, Map<K2, int>> table) =>
          table.values.fold<int>(0, (sum, row) => sum + row.length);

      final table5Rows = table5.values.fold<int>(
        0,
        (sum, rows) => sum + rows.length,
      );
      final table5Cells = table5.values.fold<int>(
        0,
        (sum, rows) =>
            sum +
            rows.values.fold<int>(
              0,
              (rowSum, accuracies) => rowSum + accuracies.length,
            ),
      );

      final table6Rows = table6.values.fold<int>(
        0,
        (sum, rows) => sum + rows.length,
      );
      final table6Cells = table6.values.fold<int>(
        0,
        (sum, rows) =>
            sum +
            rows.values.fold<int>(
              0,
              (rowSum, accuracies) => rowSum + accuracies.length,
            ),
      );

      final table7Cells = table7.values.fold<int>(
        0,
        (sum, row) => sum + row.values.where((value) => value != null).length,
      );
      final table7Missing = table7.values.fold<int>(
        0,
        (sum, row) => sum + row.values.where((value) => value == null).length,
      );

      int supportedCount(int Function() check) {
        try {
          check();
          return 1;
        } on UnsupportedError {
          return 0;
        }
      }

      final diameterValues =
          standardThreads.map((thread) => thread.diameter).toSet().toList()
            ..sort();
      print(
        'Каталог резьб: ${standardThreads.length} сочетаний диаметр/шаг; диаметров: ${diameterValues.length}; диапазон M${diameterValues.first}–M${diameterValues.last}',
      );
      print('========== ОТЧЁТ ПОКРЫТИЯ ГОСТ 16093-2004 ==========');
      for (final diameter in diameterValues) {
        final threads =
            standardThreads
                .where((thread) => thread.diameter == diameter)
                .toList()
              ..sort((a, b) => a.pitch.compareTo(b.pitch));
        print(
          'M$diameter: ${threads.map((thread) => thread.pitch).join(', ')}',
        );
        for (final thread in threads) {
          // Индекс диапазона задаётся теми же границами, что и в расчётном модуле.
          final diameterRange = diameter <= 5.6
              ? 0
              : diameter <= 11.2
              ? 1
              : diameter <= 22.4
              ? 2
              : diameter <= 45.0
              ? 3
              : diameter <= 90.0
              ? 4
              : 5;
          final extPitch = <int>[];
          final intPitch = <int>[];
          for (final accuracy in [3, 4, 5, 6, 7, 8, 9, 10]) {
            if (supportedCount(
                  () => ThreadGostPitchDiameterTables.externalFor(
                    diameterRange: diameterRange,
                    pitch: thread.pitch,
                    accuracy: accuracy,
                  ),
                ) ==
                1) {
              extPitch.add(accuracy);
            }
          }
          for (final accuracy in [4, 5, 6, 7, 8, 9]) {
            if (supportedCount(
                  () => ThreadGostPitchDiameterTables.internalFor(
                    diameterRange: diameterRange,
                    pitch: thread.pitch,
                    accuracy: accuracy,
                  ),
                ) ==
                1) {
              intPitch.add(accuracy);
            }
          }
          final extCrest = <int>[];
          final intCrest = <int>[];
          for (final accuracy in [4, 5, 6, 7, 8]) {
            if (supportedCount(
                  () => ThreadGostCrestDiameterTables.externalFor(
                    pitch: thread.pitch,
                    accuracy: accuracy,
                  ),
                ) ==
                1) {
              extCrest.add(accuracy);
            }
            if (supportedCount(
                  () => ThreadGostCrestDiameterTables.internalFor(
                    pitch: thread.pitch,
                    accuracy: accuracy,
                  ),
                ) ==
                1) {
              intCrest.add(accuracy);
            }
          }
          final positions = <String>[];
          for (final position in [
            'd',
            'e',
            'f',
            'g',
            'h',
            'E',
            'F',
            'G',
            'H',
          ]) {
            if (supportedCount(
                  () => ThreadGostAccuracyTables.basicDeviationFor(
                    thread.pitch,
                    position,
                  ),
                ) ==
                1) {
              positions.add(position);
            }
          }
          print(
            '  P=${thread.pitch}: d2=$extPitch; D2=$intPitch; d=$extCrest; D1=$intCrest; отклонения=$positions',
          );
        }
      }
      print(
        'Таблица 3 (d): шагов: ${table3.length}; ячеек: ${countCells(table3)}',
      );
      print(
        'Таблица 4 (D1): шагов: ${table4.length}; ячеек: ${countCells(table4)}',
      );
      print(
        'Таблица 5 (d2): диапазонов: ${table5.length}; строк шагов: $table5Rows; ячеек: $table5Cells',
      );
      print(
        'Таблица 6 (D2): диапазонов: ${table6.length}; строк шагов: $table6Rows; ячеек: $table6Cells',
      );
      print(
        'Таблица 7: шагов: ${table7.length}; значений: $table7Cells; прочерков: $table7Missing',
      );

      for (final range in <dynamic>{
        ...table5.keys.toSet(),
        ...table6.keys.toSet(),
      }.toList()..sort()) {
        final externalRows = table5[range] ?? {};
        final internalRows = table6[range] ?? {};
        final allPitches = {...externalRows.keys, ...internalRows.keys}.toList()
          ..sort();
        print('Диапазон $range:');
        for (final pitch in allPitches) {
          final externalAccuracies = (externalRows[pitch]?.keys.toList() ?? [])
            ..sort();
          final internalAccuracies = (internalRows[pitch]?.keys.toList() ?? [])
            ..sort();
          print('  P=$pitch: d2=$externalAccuracies; D2=$internalAccuracies');
        }
      }

      print('===================================================');

      expect(table3, isNotEmpty);
      expect(table4, isNotEmpty);
      expect(table5.keys, containsAll([0, 1, 2, 3, 4, 5]));
      expect(table6.keys, containsAll([0, 1, 2, 3, 4, 5]));
      expect(table7, isNotEmpty);

      // Таблицы 3 и 4 продублированы в двух классах.
      expect(
        ThreadGostCrestDiameterTables.external,
        equals(table3),
        reason: 'Таблица 3 должна совпадать в обоих источниках данных.',
      );
      expect(
        ThreadGostCrestDiameterTables.internal,
        equals(table4),
        reason: 'Таблица 4 должна совпадать в обоих источниках данных.',
      );

      // Все допуски должны быть положительными; нулевые значения здесь
      // не являются допустимыми табличными допусками.
      for (final row in table3.values) {
        for (final value in row.values) {
          expect(value, greaterThan(0));
        }
      }
      for (final row in table4.values) {
        for (final value in row.values) {
          expect(value, greaterThan(0));
        }
      }
      for (final ranges in [table5, table6]) {
        for (final rows in ranges.values) {
          for (final accuracies in rows.values) {
            for (final value in accuracies.values) {
              expect(value, greaterThan(0));
            }
          }
        }
      }
    });
  });
}
