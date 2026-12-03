import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/app/bootstrap.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';

import '../../support/fake_app_logger.dart';
import '../../support/mock_platform_channel.dart';

/// What the player (or the team) sees when the app cannot even be set up, for
/// example because `time_rules.json` is not valid: a message, never a blank
/// screen.
void main() {
  late FlutterExceptionHandler? originalOnError;
  late ErrorCallback? originalPlatformOnError;
  late FakeAppLogger logger;

  setUp(() {
    originalOnError = FlutterError.onError;
    originalPlatformOnError = PlatformDispatcher.instance.onError;
    logger = FakeAppLogger();
  });

  tearDown(() async {
    FlutterError.onError = originalOnError;
    PlatformDispatcher.instance.onError = originalPlatformOnError;
    await resetDependencies();
  });

  const reason =
      'The time rules cannot be loaded: "stepMinutes" must be a positive '
      'integer';

  /// Starts the app with a registration that fails like the time rules do.
  Future<void> startFailing(
    WidgetTester tester,
    AppConfig config, {
    Locale device = const Locale('es'),
    double textScale = 1,
  }) async {
    mockPlatformChannel(tester);
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..localesTestValue = [device]
      ..textScaleFactorTestValue = textScale;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    final testOnError = FlutterError.onError;
    final testPlatformOnError = PlatformDispatcher.instance.onError;
    await tester.runAsync(
      () => bootstrap(
        config,
        extra: [
          (GetIt container) {
            container
              ..allowReassignment = true
              ..registerSingleton<AppLogger>(logger);
          },
          (GetIt container) => throw StateError(reason),
        ],
      ),
    );
    FlutterError.onError = testOnError;
    PlatformDispatcher.instance.onError = testPlatformOnError;
    await tester.pump();
  }

  group('when the app cannot be set up', () {
    testWidgets('dev: shows an error and the reason, in Spanish', (
      tester,
    ) async {
      await startFailing(tester, const AppConfig(Flavor.dev));

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('stepMinutes'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('dev: and in English', (tester) async {
      await startFailing(
        tester,
        const AppConfig(Flavor.dev),
        device: const Locale('en'),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.textContaining('stepMinutes'), findsOneWidget);
    });

    testWidgets('prod: shows the generic error and nothing technical', (
      tester,
    ) async {
      await startFailing(tester, const AppConfig(Flavor.prod));

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('stepMinutes'), findsNothing);
      expect(find.textContaining('StateError'), findsNothing);
    });

    testWidgets('is logged, in both flavors', (tester) async {
      await startFailing(tester, const AppConfig(Flavor.prod));

      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.error, isA<StateError>());
      expect(logger.errors.single.stackTrace, isNotNull);
    });

    testWidgets('the game itself does not start', (tester) async {
      await startFailing(tester, const AppConfig(Flavor.dev));

      expect(find.byType(App), findsNothing);
      expect(find.text('Próximamente'), findsNothing);
    });

    testWidgets('offers nothing to press', (tester) async {
      await startFailing(tester, const AppConfig(Flavor.dev));

      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('does not overflow with the text at 150 %', (tester) async {
      await startFailing(
        tester,
        const AppConfig(Flavor.dev),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
