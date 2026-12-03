import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/usecases/get_language.dart';
import 'package:querencia/features/settings/domain/usecases/save_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

import '../../support/fake_app_logger.dart';
import '../../support/fake_has_saved_game.dart';

class _MockGetLanguage extends Mock implements GetLanguage {}

class _MockSaveLanguage extends Mock implements SaveLanguage {}

void main() {
  late _MockGetLanguage getLanguage;
  late _MockSaveLanguage saveLanguage;
  // The bloc is created inside each test, in the zone where time is simulated,
  // so the pump of the tester also runs its events.
  LocaleBloc? created;
  late LocaleBloc bloc;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(AppLanguage.es);
  });

  setUp(() {
    getLanguage = _MockGetLanguage();
    saveLanguage = _MockSaveLanguage();
    router = createRouter(hasSavedGame: FakeHasSavedGame());
    when(() => getLanguage(any())).thenAnswer(
      (_) async => right<Failure, AppLanguage?>(null),
    );
    when(() => saveLanguage(any())).thenAnswer((_) async => right(unit));
    created = null;
  });

  tearDown(() => created?.close());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    bloc = created = LocaleBloc(
      getLanguage: getLanguage,
      saveLanguage: saveLanguage,
      logger: FakeAppLogger(),
      deviceLocale: () => const Locale('es'),
    );
    await tester.pumpWidget(App(router: router, localeBloc: bloc));
    await tester.pumpAndSettle();
  }

  testWidgets('starts in the language of the bloc', (tester) async {
    await pumpApp(tester);

    expect(find.text('Próximamente'), findsOneWidget);
  });

  testWidgets('switching the language changes the texts', (tester) async {
    await pumpApp(tester);

    bloc.add(const LocaleChanged(AppLanguage.en));
    await tester.pumpAndSettle();

    expect(find.text('Coming soon'), findsOneWidget);
    expect(find.text('Próximamente'), findsNothing);

    bloc.add(const LocaleChanged(AppLanguage.es));
    await tester.pumpAndSettle();

    expect(find.text('Próximamente'), findsOneWidget);
  });

  testWidgets('the app is not recreated: the route and the router stay', (
    tester,
  ) async {
    await pumpApp(tester);
    router.go(RoutePaths.menu);
    await tester.pumpAndSettle();
    final routerBefore = tester.widget<MaterialApp>(find.byType(MaterialApp));

    bloc.add(const LocaleChanged(AppLanguage.en));
    await tester.pumpAndSettle();

    expect(router.state.name, RouteNames.menu);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig,
      same(routerBefore.routerConfig),
    );
  });

  testWidgets('a saved choice read at start switches the texts', (
    tester,
  ) async {
    when(() => getLanguage(any())).thenAnswer(
      (_) async => right<Failure, AppLanguage?>(AppLanguage.en),
    );
    await pumpApp(tester);
    expect(find.text('Próximamente'), findsOneWidget);

    bloc.add(const LocaleStarted());
    await tester.pumpAndSettle();

    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('the title of the app follows the language too', (tester) async {
    await pumpApp(tester);
    bloc.add(const LocaleChanged(AppLanguage.en));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('en'));
  });

  testWidgets('without a bloc the app still follows the device', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      App(router: createRouter(hasSavedGame: FakeHasSavedGame())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coming soon'), findsOneWidget);
  });
}
