import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/repositories/map_repository.dart';
import 'package:querencia/features/map/domain/services/map_validator.dart';

part 'load_map.freezed.dart';

/// What `LoadMap` needs: the file of the map, whether it has to say where
/// the test object starts and whether it has to have a walkable zone.
@freezed
abstract class LoadMapParams with _$LoadMapParams {
  /// Creates the request to load the map called [fileName].
  const factory LoadMapParams({
    required String fileName,
    @Default(false) bool requireStart,
    @Default(false) bool requireWalkable,
  }) = _LoadMapParams;
}

/// Loads a map for the game: reads the rules and the file, checks that the map
/// follows them and gives it ready to use.
///
/// If something is wrong it says **all** that is wrong, with the issues of the
/// rules and of the map together, so that nothing has to be found one at a
/// time. Without the rules the map cannot be judged, so then only the issues
/// of the rules are given.
class LoadMap implements UseCase<WorldMap, LoadMapParams> {
  /// Creates the use case.
  const LoadMap(this._repository, {this._validator = const MapValidator()});

  final MapRepository _repository;
  final MapValidator _validator;

  @override
  Future<Either<Failure, WorldMap>> call(LoadMapParams params) async {
    final rulesResult = await _repository.loadRules();
    final documentResult = await _repository.loadDocument(params.fileName);

    final issues = <DesignDataIssue>[];
    for (final failure in [
      rulesResult.getLeft().toNullable(),
      documentResult.getLeft().toNullable(),
    ]) {
      if (failure == null) continue;
      if (failure is! DesignDataFailure) return left(failure);
      issues.addAll(failure.issues);
    }
    if (issues.isNotEmpty) return left(DesignDataFailure(issues));

    final rules = rulesResult.getRight().toNullable()!;
    final document = documentResult.getRight().toNullable()!;

    final found = _validator.validate(
      document,
      rules,
      requireStart: params.requireStart,
      requireWalkable: params.requireWalkable,
    );
    if (found.isNotEmpty) return left(DesignDataFailure(found));

    return right(
      WorldMap(
        fileName: document.fileName,
        widthInTiles: document.widthInTiles,
        heightInTiles: document.heightInTiles,
        rules: rules,
        objects: document.objects,
        collisions: document.collisions,
        start: document.start,
        walkable: document.walkableAreaFor(rules),
        drawing: document.drawingFor(rules),
      ),
    );
  }
}
