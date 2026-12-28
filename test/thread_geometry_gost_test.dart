import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/thread_calculator/domain/thread_geometry_gost.dart';

void main() {
  test('ГОСТ: внутренняя резьба M10x1.5', () {
    const geometry = GostThreadGeometry(
      nominalDiameter: 10,
      pitch: 1.5,
      type: GostThreadType.internal,
    );

    expect(geometry.toleranceField, '6H');
    expect(geometry.pitchDiameter, closeTo(9.026, 0.001));
    expect(geometry.minorDiameter, closeTo(8.376, 0.001));
  });

  test('ГОСТ: наружная резьба M10x1.5', () {
    const geometry = GostThreadGeometry(
      nominalDiameter: 10,
      pitch: 1.5,
      type: GostThreadType.external,
    );

    expect(geometry.toleranceField, '6g');
    expect(geometry.pitchDiameter, closeTo(9.026, 0.001));
    expect(geometry.minorDiameter, closeTo(8.376, 0.001));
    expect(geometry.externalRootDiameter, closeTo(8.160, 0.001));
  });

  test('Недопустимый диаметр отклоняется', () {
    final geometry = GostThreadGeometry(
      nominalDiameter: 101,
      pitch: 1.5,
      type: GostThreadType.internal,
    );

    expect(geometry.isValid, false);
    expect(() => geometry.basicDimensions, throwsArgumentError);
  });
}
