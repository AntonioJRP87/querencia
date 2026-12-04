import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/presentation/widgets/joystick_side_switch.dart';

void main() {
  Future<void> pumpSwitch(
    WidgetTester tester, {
    JoystickSide side = JoystickSide.left,
    ValueChanged<JoystickSide>? onChanged,
    Locale locale = const Locale('es'),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: JoystickSideSwitch(
              side: side,
              onChanged: onChanged ?? (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the label and both sides in Spanish', (tester) async {
    await pumpSwitch(tester);

    expect(find.text('Lado del joystick'), findsOneWidget);
    expect(find.text('Izquierda'), findsOneWidget);
    expect(find.text('Derecha'), findsOneWidget);
  });

  testWidgets('shows the label and both sides in English', (tester) async {
    await pumpSwitch(tester, locale: const Locale('en'));

    expect(find.text('Joystick side'), findsOneWidget);
    expect(find.text('Left'), findsOneWidget);
    expect(find.text('Right'), findsOneWidget);
  });

  testWidgets('tapping the other side reports it', (tester) async {
    final changes = <JoystickSide>[];
    await pumpSwitch(tester, onChanged: changes.add);

    await tester.tap(find.text('Derecha'));
    await tester.pump();

    expect(changes, [JoystickSide.right]);
  });

  testWidgets('each side is at least 48 x 48 dp', (tester) async {
    await pumpSwitch(tester);

    for (final label in ['Izquierda', 'Derecha']) {
      final size = tester.getSize(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(InkWell),
        ),
      );
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
  });

  testWidgets('stays inside the screen', (tester) async {
    await pumpSwitch(tester);

    final box = tester.getRect(find.byType(JoystickSideSwitch));
    expect(box.right, lessThanOrEqualTo(800));
    expect(box.top, greaterThanOrEqualTo(0));
  });

  for (final locale in ['es', 'en']) {
    testWidgets('does not overflow at 150 % ($locale)', (tester) async {
      await pumpSwitch(tester, locale: Locale(locale), textScale: 1.5);

      expect(tester.takeException(), isNull);
    });
  }
}
