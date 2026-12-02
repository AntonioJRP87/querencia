import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every call on the platform channel (screen orientation, system
/// chrome...) with null, and returns the calls received, in order.
///
/// Tests that start the app need it: `bootstrap` waits for the platform.
List<MethodCall> mockPlatformChannel(WidgetTester tester) {
  final calls = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      calls.add(call);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}
