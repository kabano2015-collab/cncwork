import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_gost_engagement_tables.dart';

void main() {
  group('ThreadGostEngagementTables — таблица 8 ГОСТ 16093-2004', () {
    test('M8 x 1.25: проверяет границы S и N', () {
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 8,
          pitch: 1.25,
          engagementLength: 4.0,
        ),
        'S',
      );
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 8,
          pitch: 1.25,
          engagementLength: 4.001,
        ),
        'N',
      );
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 8,
          pitch: 1.25,
          engagementLength: 12.0,
        ),
        'N',
      );
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 8,
          pitch: 1.25,
          engagementLength: 12.001,
        ),
        'L',
      );
    });

    test('M10 x 1.5: проверяет границы S и N', () {
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 1.5,
          engagementLength: 5.0,
        ),
        'S',
      );
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 1.5,
          engagementLength: 5.001,
        ),
        'N',
      );
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 1.5,
          engagementLength: 15.0,
        ),
        'N',
      );
      expect(
        ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 1.5,
          engagementLength: 15.001,
        ),
        'L',
      );
    });

    test('отклоняет нулевую и отрицательную длину', () {
      expect(
        () => ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 1.5,
          engagementLength: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 1.5,
          engagementLength: -1,
        ),
        throwsArgumentError,
      );
    });

    test('отклоняет неподдерживаемое сочетание диаметра и шага', () {
      expect(
        () => ThreadGostEngagementTables.groupFor(
          diameter: 10,
          pitch: 2.0,
          engagementLength: 8,
        ),
        throwsUnsupportedError,
      );
    });
  });
}
