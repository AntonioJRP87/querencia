import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/safe_zone.dart';

void main() {
  const childKey = Key('child');

  Future<void> pumpZone(
    WidgetTester tester, {
    EdgeInsets systemPadding = EdgeInsets.zero,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 360),
          padding: systemPadding,
        ),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: SafeZone(child: SizedBox.expand(key: childKey)),
        ),
      ),
    );
  }

  testWidgets('leaves 32 dp on the sides and 8 dp above and below', (
    tester,
  ) async {
    await pumpZone(tester);

    final rect = tester.getRect(find.byKey(childKey));

    expect(rect.left, 32);
    expect(rect.right, 800 - 32);
    expect(rect.top, 8);
    expect(rect.bottom, 360 - 8);
  });

  testWidgets('respects a bigger system inset such as a notch', (
    tester,
  ) async {
    await pumpZone(
      tester,
      systemPadding: const EdgeInsets.only(left: 50, top: 20),
    );

    final rect = tester.getRect(find.byKey(childKey));

    expect(rect.left, 50);
    expect(rect.top, 20);
    expect(rect.right, 800 - 32);
    expect(rect.bottom, 360 - 8);
  });
}
