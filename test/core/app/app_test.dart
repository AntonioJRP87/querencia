import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_theme.dart';
import '../../support/fake_has_saved_game.dart';

void main() {
  late GoRouter router;

  setUp(() => router = createRouter(hasSavedGame: FakeHasSavedGame()));

  Future<void> pumpApp(
    WidgetTester tester,
    Locale device, {
    Locale? also,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [device, ?also];
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    await tester.pumpWidget(App(router: router));
    await tester.pumpAndSettle();
  }

  group('App texts follow the device language', () {
    testWidgets('Spanish device shows Spanish', (tester) async {
      await pumpApp(tester, const Locale('es'));

      expect(find.text('Querencia'), findsOneWidget);
      expect(find.text('Próximamente'), findsOneWidget);
    });

    testWidgets('English device shows English', (tester) async {
      await pumpApp(tester, const Locale('en', 'US'));

      expect(find.text('Querencia'), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
    });

    testWidgets('only the first device language counts (RF-17)', (
      tester,
    ) async {
      await pumpApp(tester, const Locale('fr'), also: const Locale('es'));

      expect(find.text('Coming soon'), findsOneWidget);
    });

    testWidgets('French device falls back to English', (tester) async {
      await pumpApp(tester, const Locale('fr'));

      expect(find.text('Coming soon'), findsOneWidget);
    });
  });

  group('App theme and navigation', () {
    testWidgets('applies the base theme to the provisional screen', (
      tester,
    ) async {
      await pumpApp(tester, const Locale('es'));

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final title = tester.widget<Text>(find.text('Querencia'));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));

      expect(app.theme, AppTheme.light);
      expect(title.style!.fontSize, 20);
      expect(
        scaffold.backgroundColor ?? AppTheme.light.scaffoldBackgroundColor,
        AppColors.paper,
      );
    });

    testWidgets('starts on the test home route', (tester) async {
      await pumpApp(tester, const Locale('es'));

      expect(router.state.name, RouteNames.homeTest);
    });

    testWidgets('nothing overflows with text at 150 %', (tester) async {
      await pumpApp(tester, const Locale('es'));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
