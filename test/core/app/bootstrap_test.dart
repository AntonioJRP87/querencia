import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/app/bootstrap.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';

import '../../support/fake_app_logger.dart';
import '../../support/mock_platform_channel.dart';

void main() {
  late FlutterExceptionHandler? originalOnError;
  late ErrorCallback? originalPlatformOnError;

  setUp(() {
    originalOnError = FlutterError.onError;
    originalPlatformOnError = PlatformDispatcher.instance.onError;
  });

  tearDown(() async {
    FlutterError.onError = originalOnError;
    PlatformDispatcher.instance.onError = originalPlatformOnError;
    await resetDependencies();
  });

  group('installErrorHandlers', () {
    test('sends Flutter framework errors to the logger', () {
      final logger = FakeAppLogger();
      installErrorHandlers(logger);

      final error = StateError('widget failed');
      FlutterError.onError!(FlutterErrorDetails(exception: error));

      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.error, error);
    });

    test('sends uncaught asynchronous errors to the logger', () {
      final logger = FakeAppLogger();
      installErrorHandlers(logger);

      final error = StateError('async failed');
      final handled = PlatformDispatcher.instance.onError!(
        error,
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.error, error);
      expect(logger.errors.single.stackTrace, isNotNull);
    });
  });

  group('bootstrap', () {
    testWidgets('registers dependencies and shows the app', (tester) async {
      mockPlatformChannel(tester);
      await tester.runAsync(() => bootstrap(const AppConfig(Flavor.dev)));
      // The loading screen animates for ever, so settling would never end.
      await tester.pump();

      expect(getIt<AppConfig>().flavor, Flavor.dev);
      expect(getIt<AppLogger>(), isA<DeveloperLogger>());
      expect(find.byType(App), findsOneWidget);
    });

    testWidgets('runs the extra registrations of the entry point', (
      tester,
    ) async {
      mockPlatformChannel(tester);
      var called = false;

      await tester.runAsync(
        () => bootstrap(
          const AppConfig(Flavor.dev),
          extra: [(GetIt container) => called = true],
        ),
      );

      expect(called, isTrue);
    });

    testWidgets('gives the app the router of the container', (tester) async {
      mockPlatformChannel(tester);
      await tester.runAsync(() => bootstrap(const AppConfig(Flavor.prod)));
      // The loading screen animates for ever, so settling would never end.
      await tester.pump();

      final app = tester.widget<App>(find.byType(App));
      expect(app.router, same(getIt<GoRouter>()));
    });
  });
}
