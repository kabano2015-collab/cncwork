import 'package:flutter_test/flutter_test.dart';

import 'package:cncwork/features/thread_calculator/domain/thread_gost_engagement_tables.dart';

void main() {
  group('ГОСТ 16093-2004 — группа длины свинчивания (таблица 8)', () {
    test('границы S/N/L проверяются включительно по таблице', () {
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

    test('некорректная длина и отсутствующее сочетание отклоняются', () {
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
          pitch: 0.2,
          engagementLength: 4,
        ),
        throwsUnsupportedError,
      );
    });
  });
}
