import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/entities/player_look_art.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';
import 'package:querencia/features/player/domain/services/layer_art_reader.dart';
import 'package:querencia/features/player/domain/services/player_layers.dart';

/// What `LoadPlayerClipArt` needs.
class LoadPlayerClipArtParams extends Equatable {
  /// Creates the request to load [animation] in the direction [facing].
  const LoadPlayerClipArtParams({
    required this.catalog,
    required this.look,
    required this.animation,
    required this.facing,
    this.tool,
    this.sheets = const {},
  });

  /// The catalog, already loaded.
  final PlayerCatalog catalog;

  /// The look of the player.
  final PlayerLook look;

  /// The animation.
  final PlayerAnimation animation;

  /// The direction.
  final AnimalFacing facing;

  /// The tool in the hand, or null for the tool by default of the animation.
  final String? tool;

  /// The sheets already read (those of the look), so that only the others
  /// are read.
  final Map<PlayerLayer, SpriteSheet> sheets;

  @override
  List<Object?> get props => [catalog, look, animation, facing, tool, sheets];
}

/// Loads the art of a clip when it is asked for (spec 010, D-1): the
/// atlases of the layers of [LoadPlayerClipArtParams.animation] in one
/// direction only.
///
/// A tool that the animation does not use is an `InvalidToolFailure`; art
/// missing or wrong is a `PlayerArtFailure` that names the layer. An error
/// that the repository throws becomes an [UnexpectedFailure].
class LoadPlayerClipArt
    implements UseCase<PlayerClipArt, LoadPlayerClipArtParams> {
  /// Creates the use case.
  const LoadPlayerClipArt({
    required this._repository,
    this._layers = const PlayerLayers(),
  });

  final PlayerRepository _repository;
  final PlayerLayers _layers;

  @override
  Future<Either<Failure, PlayerClipArt>> call(
    LoadPlayerClipArtParams params,
  ) async {
    try {
      return await _load(params);
    } on Object catch (error) {
      return left(
        UnexpectedFailure('The art of the player failed', cause: error),
      );
    }
  }

  Future<Either<Failure, PlayerClipArt>> _load(
    LoadPlayerClipArtParams params,
  ) async {
    final catalog = params.catalog;
    final spec = catalog.specOf(params.animation);
    if (spec == null) {
      return left(
        UnexpectedFailure(
          'The catalog has no ${params.animation.wire}',
        ),
      );
    }
    final layersResult = _layers.layersFor(
      params.look,
      spec,
      tool: params.tool,
    );
    final layers = layersResult.toNullable();
    if (layers == null) return left(layersResult.getLeft().toNullable()!);

    final clips = [(params.animation, params.facing)];
    final reader = LayerArtReader(_repository);
    final arts = <PlayerLayerArt>[];
    for (final layer in layers) {
      final read = await reader.read(
        layer,
        clips,
        catalog,
        known: params.sheets[layer],
      );
      final art = read.toNullable();
      if (art == null) return left(read.getLeft().toNullable()!);
      arts.add(art);
    }
    return right(
      PlayerClipArt(
        animation: params.animation,
        facing: params.facing,
        layers: arts,
      ),
    );
  }
}
