import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/session/data/datasources/time_rules_source.dart';

import '../../../support/fake_app_logger.dart';

/// An asset bundle that serves one text for the time rules file.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this._text);

  final String? _text;

  @override
  Future<ByteData> load(String key) async {
    final text = _text;
    if (text == null) throw Exception('Unable to load asset: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAppLogger logger;

  setUp(() => logger = FakeAppLogger());

  test('loads the bundled time_rules.json', () async {
    final source = TimeRulesSource(logger: logger);

    final result = await source.load();

    final expected = TimeRules.fromJson(
      jsonDecode(File('assets/data/time_rules.json').readAsStringSync())
          as Map<String, Object?>,
    );
    expect(result.getRight().toNullable(), expected);
    expect(logger.calls, isEmpty);
  });

  test('loads the rules from the bundle it is given', () async {
    final source = TimeRulesSource(
      logger: logger,
      bundle: _FakeBundle(
        '{"stepMinutes": 10, "maxCatchUpDays": 2, "autosaveSeconds": 5}',
      ),
    );

    expect(
      (await source.load()).getRight().toNullable(),
      const TimeRules(stepMinutes: 10, maxCatchUpDays: 2, autosaveSeconds: 5),
    );
  });

  group('a file that cannot be used', () {
    Future<void> expectFailure(String? text) async {
      final source = TimeRulesSource(logger: logger, bundle: _FakeBundle(text));

      final result = await source.load();

      expect(result.getLeft().toNullable(), isA<Failure>());
      expect(logger.errors, hasLength(1));
    }

    test('is not found', () => expectFailure(null));

    test('is not JSON', () => expectFailure('this is not json'));

    test('is not an object', () => expectFailure('[1, 2, 3]'));

    test('lacks a value', () => expectFailure('{"stepMinutes": 15}'));

    test('has a value that is not positive', () {
      return expectFailure(
        '{"stepMinutes": 0, "maxCatchUpDays": 60, "autosaveSeconds": 30}',
      );
    });
  });
}
