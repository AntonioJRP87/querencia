import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:querencia/core/app/bootstrap.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/injection_container.dart';

import '../../support/mock_platform_channel.dart';

const _setOrientations = 'SystemChrome.setPreferredOrientations';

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

  // bootstrap replaces the global error handlers; give them back right away so
  // a failing expect is reported normally.
  Future<void> start(
    WidgetTester tester,
    AppConfig config, {
    List<Registration> extra = const [],
  }) async {
    final testOnError = FlutterError.onError;
    final testPlatformOnError = PlatformDispatcher.instance.onError;
    await tester.runAsync(() => bootstrap(config, extra: extra));
    FlutterError.onError = testOnError;
    PlatformDispatcher.instance.onError = testPlatformOnError;
  }

  group('bootstrap orientation', () {
    testWidgets('allows only landscape left and right', (tester) async {
      final calls = mockPlatformChannel(tester);

      await start(tester, const AppConfig(Flavor.dev));

      final call = calls.singleWhere((c) => c.method == _setOrientations);
      expect(call.arguments, [
        'DeviceOrientation.landscapeLeft',
        'DeviceOrientation.landscapeRight',
      ]);
    });

    testWidgets('never allows a portrait orientation', (tester) async {
      final calls = mockPlatformChannel(tester);

      await start(tester, const AppConfig(Flavor.prod));

      final call = calls.singleWhere((c) => c.method == _setOrientations);
      for (final orientation in call.arguments as List<Object?>) {
        expect(
          orientation.toString().toLowerCase(),
          isNot(contains('portrait')),
        );
      }
    });

    testWidgets('locks the orientation before registering dependencies', (
      tester,
    ) async {
      final calls = mockPlatformChannel(tester);
      var lockedWhenRegistering = false;

      await start(
        tester,
        const AppConfig(Flavor.dev),
        extra: [
          (GetIt container) => lockedWhenRegistering = calls.any(
            (c) => c.method == _setOrientations,
          ),
        ],
      );

      expect(lockedWhenRegistering, isTrue);
    });
  });
}
