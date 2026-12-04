import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/repositories/controls_repository.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';

part 'load_controls_setup.freezed.dart';

/// What `LoadControlsSetup` needs: the file of the map to play on.
@freezed
abstract class LoadControlsSetupParams with _$LoadControlsSetupParams {
  /// Creates the request to load the setup with the map called [fileName].
  const factory LoadControlsSetupParams({required String fileName}) =
      _LoadControlsSetupParams;
}

/// Loads everything that the game of the controls needs to start: the map and
/// the rules of the controls and of the camera.
///
/// The map has to say where the player starts and to have a walkable zone. If
/// something is wrong it says **all** that is wrong, with the issues of the
/// rules of the controls, of the camera and of the map (with its own rules)
/// together, in that order, so nothing has to be found one at a time. A
/// failure that is not about the data (the disk, something unexpected) is
/// given as it is, since there is nothing to list.
class LoadControlsSetup
    implements UseCase<ControlsSetup, LoadControlsSetupParams> {
  /// Creates the use case.
  const LoadControlsSetup({
    required this._loadMap,
    required this._repository,
  });

  final LoadMap _loadMap;
  final ControlsRepository _repository;

  @override
  Future<Either<Failure, ControlsSetup>> call(
    LoadControlsSetupParams params,
  ) async {
    final controls = await _repository.loadControlsRules();
    final camera = await _repository.loadCameraRules();
    final action = await _repository.loadActionRules();
    final map = await _loadMap(
      LoadMapParams(
        fileName: params.fileName,
        requireStart: true,
        requireWalkable: true,
      ),
    );

    final issues = <DesignDataIssue>[];
    for (final failure in [
      controls.getLeft().toNullable(),
      camera.getLeft().toNullable(),
      action.getLeft().toNullable(),
      map.getLeft().toNullable(),
    ]) {
      if (failure == null) continue;
      if (failure is! DesignDataFailure) return left(failure);
      issues.addAll(failure.issues);
    }
    if (issues.isNotEmpty) return left(DesignDataFailure(issues));

    return right(
      ControlsSetup(
        map: map.getRight().toNullable()!,
        controls: controls.getRight().toNullable()!,
        camera: camera.getRight().toNullable()!,
        action: action.getRight().toNullable()!,
      ),
    );
  }
}
