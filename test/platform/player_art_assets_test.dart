import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The art of the player (spec 010d, T7): `assets/player/` is in the app of both
/// flavors and the prod build is checked for its index.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final ci = File('.github/workflows/ci.yml').readAsStringSync();

  test('the folder has an index and a note of where its art comes from', () {
    final index = File('assets/player/player_art_index.json');
    expect(index.existsSync(), isTrue);
    final json = jsonDecode(index.readAsStringSync()) as Map<String, Object?>;
    final catalog =
        jsonDecode(File('assets/data/player_catalog.json').readAsStringSync())
            as Map<String, Object?>;
    expect(json['fps'], catalog['fps']);
    expect(json['models'], isA<Map<String, Object?>>());
    expect(File('assets/player/PROVENANCE.md').existsSync(), isTrue);
  });

  test('the whole folder is an asset for every flavor, not only for dev', () {
    final lines = pubspec.split('\n');
    final at = lines.indexWhere((l) => l.trim() == '- assets/player/');
    expect(at, isNonNegative, reason: 'assets/player/ is not declared');
    // A plain entry: no `path:`/`flavors:` block, so prod carries it too.
    expect(lines[at].trim().startsWith('- path'), isFalse);
    expect(pubspec, isNot(contains('path: assets/player')));
  });

  test(
    'the prod build check wants the index and still refuses the test art',
    () {
      expect(
        ci,
        contains('flutter_assets/assets/player/player_art_index.json'),
      );
      expect(ci, contains('flutter_assets/assets/sprites/'));
      // ... and that the index of the art covers the 52 layers of the catalog.
      expect(ci, contains("jq '.models | length'"));
      expect(ci, contains(r'[ "$layers" = 52 ]'));
    },
  );
}
