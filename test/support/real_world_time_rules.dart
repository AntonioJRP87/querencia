import 'dart:io';

import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

import 'fake_asset_bundle.dart';

/// Reads the real `assets/data/world_time.json` from the disk, so a change
/// of the file shows in the tests that use it.
Future<WorldTimeRules> readWorldTimeRules() async {
  const path = WorldTimeRulesSource.assetPath;
  final read = await WorldTimeRulesSource(
    bundle: FakeAssetBundle({path: File(path).readAsStringSync()}),
  ).load();
  if (read.issues.isNotEmpty) {
    throw StateError('The real world_time.json has issues: ${read.issues}');
  }
  return read.rules;
}
