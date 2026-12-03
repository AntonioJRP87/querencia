import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/main_dev.dart' as dev;
import 'package:querencia/main_prod.dart' as prod;

import 'support/mock_platform_channel.dart';

void main() {
  late FlutterExceptionHandler? originalOnError;
  late ErrorCallback? originalPlatformOnError;

  setUp(() {
    originalOnError = FlutterError.onError;
    originalPlatformOnError = PlatformDispatcher.instance.onError;
  });

  // main() installs the global error handlers; give them back.
  tearDown(() async {
    FlutterError.onError = originalOnError;
    PlatformDispatcher.instance.onError = originalPlatformOnError;
    await resetDependencies();
  });

  testWidgets('main_dev starts the app with the dev flavor', (tester) async {
    mockPlatformChannel(tester);
    await tester.runAsync(dev.main);
    // The loading screen animates for ever, so settling would never end.
    await tester.pump();

    expect(getIt<AppConfig>().isDev, isTrue);
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('main_prod starts the app with the prod flavor', (tester) async {
    mockPlatformChannel(tester);
    await tester.runAsync(prod.main);
    // The loading screen animates for ever, so settling would never end.
    await tester.pump();

    expect(getIt<AppConfig>().isDev, isFalse);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
