import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_calculator.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_geometry_gost.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_accuracy_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_crest_diameter_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_pitch_diameter_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_gost_tolerance_tables.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_tolerance_gost.dart';

void main() {
  group('ГОСТ 16093-2004 — регрессионные проверки допусков', () {
    test('контрольные основные отклонения таблицы 7', () {
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.5, 'g'), -32);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.5, 'G'), 32);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.5, 'h'), 0);
      expect(ThreadGostAccuracyTables.basicDeviationFor(1.5, 'H'), 0);
      expect(
        () => ThreadGostAccuracyTables.basicDeviationFor(0.2, 'e'),
        throwsUnsupportedError,
      );
    });

    test('положение поля допуска задаёт правильную сторону отклонения', () {
      final internalH = ThreadToleranceGost.calculate(
        geometry: _geometry(10, 1.5, GostThreadType.internal),
        pitchDiameterAccuracy: 6,
        crestDiameterAccuracy: 6,
        basicDeviationPosition: 'H',
      );
      final internalG = ThreadToleranceGost.calculate(
        geometry: _geometry(10, 1.5, GostThreadType.internal),
        pitchDiameterAccuracy: 6,
        crestDiameterAccuracy: 6,
        basicDeviationPosition: 'G',
      );
      final externalG = ThreadToleranceGost.calculate(
        geometry: _geometry(10, 1.5, GostThreadType.external),
        pitchDiameterAccuracy: 6,
        crestDiameterAccuracy: 6,
        basicDeviationPosition: 'g',
      );
      final externalH = ThreadToleranceGost.calculate(
        geometry: _geometry(10, 1.5, GostThreadType.external),
        pitchDiameterAccuracy: 6,
        crestDiameterAccuracy: 6,
        basicDeviationPosition: 'h',
      );

      expect(internalH.diameters, hasLength(2));
      expect(internalH.diameters[0].lowerDeviationMicrons, 0);
      expect(internalH.diameters[1].lowerDeviationMicrons, 0);
      expect(internalG.diameters[0].lowerDeviationMicrons, 32);
      expect(internalG.diameters[1].lowerDeviationMicrons, 32);
      expect(externalG.diameters[0].upperDeviationMicrons, -32);
      expect(externalG.diameters[1].upperDeviationMicrons, -32);
      expect(externalH.diameters[0].upperDeviationMicrons, 0);
      expect(externalH.diameters[1].upperDeviationMicrons, 0);
    });

    test('предельные размеры рассчитываются из табличного допуска', () {
      const diameter = 10.0;
      const pitch = 1.5;
      final range = ThreadGostToleranceTables.diameterRange(diameter);
      final geometry = _geometry(diameter, pitch, GostThreadType.external);
      final result = ThreadToleranceGost.calculate(
        geometry: geometry,
        pitchDiameterAccuracy: 6,
        crestDiameterAccuracy: 6,
        basicDeviationPosition: 'g',
      );
      final basicDeviation = ThreadGostAccuracyTables.basicDeviationFor(
        pitch,
        'g',
      );
      final dTolerance = ThreadGostCrestDiameterTables.externalFor(
        pitch: pitch,
        accuracy: 6,
      );
      final d2Tolerance = ThreadGostPitchDiameterTables.externalFor(
        diameterRange: range,
        pitch: pitch,
        accuracy: 6,
      );

      expect(result.diameters[0].symbol, 'd');
      expect(
        result.diameters[0].lowerDeviationMicrons,
        basicDeviation - dTolerance,
      );
      expect(result.diameters[0].upperDeviationMicrons, basicDeviation);
      expect(result.diameters[1].symbol, 'd2');
      expect(
        result.diameters[1].lowerDeviationMicrons,
        basicDeviation - d2Tolerance,
      );
      expect(result.diameters[1].upperDeviationMicrons, basicDeviation);
      for (final limit in result.diameters) {
        expect(limit.minimumSize, lessThanOrEqualTo(limit.maximumSize));
        expect(limit.toleranceMicrons, greaterThan(0));
      }
    });

    test('внутренние пределы размеров используют положительное отклонение', () {
      const diameter = 10.0;
      const pitch = 1.5;
      final range = ThreadGostToleranceTables.diameterRange(diameter);
      final result = ThreadToleranceGost.calculate(
        geometry: _geometry(diameter, pitch, GostThreadType.internal),
        pitchDiameterAccuracy: 6,
        crestDiameterAccuracy: 6,
        basicDeviationPosition: 'G',
      );
      final deviation = ThreadGostAccuracyTables.basicDeviationFor(pitch, 'G');
      final d2Tolerance = ThreadGostPitchDiameterTables.internalFor(
        diameterRange: range,
        pitch: pitch,
        accuracy: 6,
      );
      final d1Tolerance = ThreadGostCrestDiameterTables.internalFor(
        pitch: pitch,
        accuracy: 6,
      );

      expect(result.diameters[0].lowerDeviationMicrons, deviation);
      expect(
        result.diameters[0].upperDeviationMicrons,
        deviation + d2Tolerance,
      );
      expect(result.diameters[1].lowerDeviationMicrons, deviation);
      expect(
        result.diameters[1].upperDeviationMicrons,
        deviation + d1Tolerance,
      );
    });

    test('все объявленные сочетания каталога проходят расчёт без интерполяции', () {
      var successfulCalculations = 0;
      final threads = ThreadCalculator.standardThreads;

      for (final thread in threads) {
        final range = ThreadGostToleranceTables.diameterRange(thread.diameter);
        for (final type in GostThreadType.values) {
          final internal = type == GostThreadType.internal;
          final positions = internal
              ? const ['E', 'F', 'G', 'H']
              : const ['d', 'e', 'f', 'g', 'h'];
          final pitchAccuracies = internal
              ? const [4, 5, 6, 7, 8, 9]
              : const [3, 4, 5, 6, 7, 8, 9, 10];
          final crestAccuracies = internal
              ? const [4, 5, 6, 7, 8]
              : const [4, 6, 8];

          for (final position in positions) {
            try {
              ThreadGostAccuracyTables.basicDeviationFor(
                thread.pitch,
                position,
              );
            } on UnsupportedError {
              continue;
            }

            for (final pitchAccuracy in pitchAccuracies) {
              final pitchSupported = _supports(() {
                if (internal) {
                  ThreadGostPitchDiameterTables.internalFor(
                    diameterRange: range,
                    pitch: thread.pitch,
                    accuracy: pitchAccuracy,
                  );
                } else {
                  ThreadGostPitchDiameterTables.externalFor(
                    diameterRange: range,
                    pitch: thread.pitch,
                    accuracy: pitchAccuracy,
                  );
                }
              });
              if (!pitchSupported) continue;

              for (final crestAccuracy in crestAccuracies) {
                final crestSupported = _supports(() {
                  if (internal) {
                    ThreadGostCrestDiameterTables.internalFor(
                      pitch: thread.pitch,
                      accuracy: crestAccuracy,
                    );
                  } else {
                    ThreadGostCrestDiameterTables.externalFor(
                      pitch: thread.pitch,
                      accuracy: crestAccuracy,
                    );
                  }
                });
                if (!crestSupported) continue;

                final result = ThreadToleranceGost.calculate(
                  geometry: _geometry(thread.diameter, thread.pitch, type),
                  pitchDiameterAccuracy: pitchAccuracy,
                  crestDiameterAccuracy: crestAccuracy,
                  basicDeviationPosition: position,
                );
                expect(result.diameters, hasLength(2));
                for (final limit in result.diameters) {
                  expect(
                    limit.minimumSize,
                    lessThanOrEqualTo(limit.maximumSize),
                  );
                  expect(limit.toleranceMicrons, greaterThan(0));
                }
                successfulCalculations++;
              }
            }
          }
        }
      }

      expect(successfulCalculations, greaterThan(0));
      // Не фиксируем жёсткое число: оно закономерно меняется при расширении
      // каталога и добавлении проверенных строк нормативных таблиц.
      print(
        'Проверено поддерживаемых расчётных сочетаний: $successfulCalculations',
      );
    });

    test('несовместимая буква поля допуска отклоняется', () {
      expect(
        () => ThreadToleranceGost.calculate(
          geometry: _geometry(10, 1.5, GostThreadType.internal),
          basicDeviationPosition: 'g',
        ),
        throwsArgumentError,
      );
      expect(
        () => ThreadToleranceGost.calculate(
          geometry: _geometry(10, 1.5, GostThreadType.external),
          basicDeviationPosition: 'H',
        ),
        throwsArgumentError,
      );
    });
  });
}

GostThreadGeometry _geometry(
  double diameter,
  double pitch,
  GostThreadType type,
) => GostThreadGeometry(nominalDiameter: diameter, pitch: pitch, type: type);

bool _supports(void Function() lookup) {
  try {
    lookup();
    return true;
  } on UnsupportedError {
    return false;
  }
}
