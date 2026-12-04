import 'dart:io';

import 'package:querencia/features/camera/data/datasources/camera_rules_source.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/data/datasources/action_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';

import 'fake_asset_bundle.dart';

/// The rules of the controls, read from the file of the game on the disk.
Future<ControlsRules> readControlsRules() async {
  final text = File(ControlsRulesSource.assetPath).readAsStringSync();
  final result = await ControlsRulesSource(
    bundle: FakeAssetBundle({ControlsRulesSource.assetPath: text}),
  ).load();
  return result.getRight().toNullable()!;
}

/// The rules of the camera, read from the file of the game on the disk.
Future<CameraRules> readCameraRules() async {
  final text = File(CameraRulesSource.assetPath).readAsStringSync();
  final result = await CameraRulesSource(
    bundle: FakeAssetBundle({CameraRulesSource.assetPath: text}),
  ).load();
  return result.getRight().toNullable()!;
}

/// The rules of the action, read from the file of the game on the disk.
Future<ActionRules> readActionRules() async {
  final text = File(ActionRulesSource.assetPath).readAsStringSync();
  final result = await ActionRulesSource(
    bundle: FakeAssetBundle({ActionRulesSource.assetPath: text}),
  ).load();
  return result.getRight().toNullable()!;
}
