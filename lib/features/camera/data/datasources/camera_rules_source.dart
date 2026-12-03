import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';

/// Reads the rules of the camera from `assets/data/camera_rules.json`.
///
/// Whatever is wrong with the file comes back as issues of that file, all of
/// them together.
class CameraRulesSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  CameraRulesSource({AssetBundle? bundle})
    : _reader = RulesFileReader(fileName: 'camera_rules.json', bundle: bundle);

  final RulesFileReader _reader;

  /// Path of the rules in the app bundle.
  static const String assetPath = 'assets/data/camera_rules.json';

  /// Loads and checks the rules.
  Future<Either<Failure, CameraRules>> load() async {
    final read = await _reader.read();
    final fields = read.toNullable();
    if (fields == null) return left(read.getLeft().toNullable()!);

    final zoom = fields.positiveNumber('zoom');
    final settle = fields.positiveNumber('settleSeconds');
    final central = fields.aboveZeroUpToOne('centralZoneFraction');
    final snap = fields.positiveNumber('snapDp');
    final weight = fields.fromZeroToOne('followerWeight');
    if (fields.hasIssues) return left(fields.failure);

    return right(
      CameraRules(
        zoom: zoom!,
        settleSeconds: settle!,
        centralZoneFraction: central!,
        snapDp: snap!,
        followerWeight: weight!,
      ),
    );
  }
}
