import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/core/ui/button_group.dart';

void main() {
  Future<void> pumpGroup(
    WidgetTester tester, {
    required double width,
    int buttons = 2,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: ButtonGroup(
                children: [
                  for (var i = 0; i < buttons; i++)
                    FilledButton(
                      key: ValueKey('button-$i'),
                      onPressed: () {},
                      child: Text('Button $i'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('separates buttons on the same row by 8 dp', (tester) async {
    await pumpGroup(tester, width: 600);

    final first = tester.getRect(find.byKey(const ValueKey('button-0')));
    final second = tester.getRect(find.byKey(const ValueKey('button-1')));

    expect(second.top, first.top);
    expect(second.left - first.right, AppSpacing.buttonGap);
    expect(AppSpacing.buttonGap, 8);
  });

  testWidgets('separates buttons that wrap to the next row by 8 dp', (
    tester,
  ) async {
    await pumpGroup(tester, width: 150);

    final first = tester.getRect(find.byKey(const ValueKey('button-0')));
    final second = tester.getRect(find.byKey(const ValueKey('button-1')));

    expect(second.left, first.left);
    expect(second.top - first.bottom, AppSpacing.buttonGap);
  });

  testWidgets('keeps every button at least 48 dp tall', (tester) async {
    await pumpGroup(tester, width: 600, buttons: 3);

    for (var i = 0; i < 3; i++) {
      final size = tester.getSize(find.byKey(ValueKey('button-$i')));
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTapSize));
    }
  });
}
