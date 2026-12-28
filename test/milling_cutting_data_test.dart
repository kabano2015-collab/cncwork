import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/features/milling_calculator/domain/milling_cutting_data.dart';

void main() {
  group('MillingCuttingData', () {
    test('provides separate starting ranges for carbide and HSS', () {
      final carbide = MillingCuttingData.recommendation(
        tool: MillingToolMaterial.carbide,
        workpiece: WorkpieceMaterial.structuralSteel,
        diameter: 10,
      );
      final hss = MillingCuttingData.recommendation(
        tool: MillingToolMaterial.hss,
        workpiece: WorkpieceMaterial.structuralSteel,
        diameter: 10,
      );

      expect(carbide.vcMin, greaterThan(hss.vcMin));
      expect(carbide.fzMin, greaterThan(hss.fzMin));
      expect(
        carbide.startingVc,
        inInclusiveRange(carbide.vcMin, carbide.vcMax),
      );
      expect(hss.startingFz, inInclusiveRange(hss.fzMin, hss.fzMax));
    });

    test('rejects invalid cutter diameter', () {
      expect(
        () => MillingCuttingData.recommendation(
          tool: MillingToolMaterial.carbide,
          workpiece: WorkpieceMaterial.titanium,
          diameter: 0,
        ),
        throwsArgumentError,
      );
    });
  });
}
