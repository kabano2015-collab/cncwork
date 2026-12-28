import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cncwork/main.dart';

void main() {
  testWidgets('Only alignment and functional sign control', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CNCWorkApp());
    expect(find.text('Выставление детали'), findsOneWidget);
    expect(find.text('Расчёт резьбы'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('distance')), '200');
    await tester.enterText(find.byKey(const ValueKey('deviation')), '2');
    await tester.pumpAndSettle();
    expect(find.text('B−'), findsOneWidget);
    await tester.tap(find.text('+/−').first);
    await tester.pumpAndSettle();
    expect(find.text('B+'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
