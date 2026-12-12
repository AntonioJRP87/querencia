import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/entities/player_look_art.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';
import 'package:querencia/features/player/domain/services/layer_art_reader.dart';
import 'package:querencia/features/player/domain/services/player_layers.dart';
import 'package:querencia/features/player/domain/services/resident_clips.dart';

/// What `LoadPlayerLookArt` needs.
class LoadPlayerLookArtParams extends Equatable {
  /// Creates the request to load the art of [look].
  const LoadPlayerLookArtParams({
    required this.catalog,
    required this.look,
    this.tired = false,
  });

  /// The catalog, already loaded.
  final PlayerCatalog catalog;

  /// The look whose art is wanted.
  final PlayerLook look;

  /// Whether to load walking without energy in place of walking.
  final bool tired;

  @override
  List<Object?> get props => [catalog, look, tired];
}

/// Loads the art of a look of the player (spec 010, RF-21 and RF-22): the
/// sheet of each of its layers and the atlases of the clips always loaded.
///
/// If the art of a layer is missing or wrong, the [Failure] names the layer
/// and nothing is loaded. An error that the repository throws becomes an
/// [UnexpectedFailure].
class LoadPlayerLookArt
    implements UseCase<PlayerLookArt, LoadPlayerLookArtParams> {
  /// Creates the use case.
  const LoadPlayerLookArt({
    required this._repository,
    this._layers = const PlayerLayers(),
    this._resident = const ResidentClips(),
  });

  final PlayerRepository _repository;
  final PlayerLayers _layers;
  final ResidentClips _resident;

  @override
  Future<Either<Failure, PlayerLookArt>> call(
    LoadPlayerLookArtParams params,
  ) async {
    try {
      return await _load(params);
    } on Object catch (error) {
      return left(
        UnexpectedFailure('The art of the player failed', cause: error),
      );
    }
  }

  Future<Either<Failure, PlayerLookArt>> _load(
    LoadPlayerLookArtParams params,
  ) async {
    final catalog = params.catalog;
    final idle = catalog.specOf(PlayerAnimation.idle);
    if (idle == null) {
      return left(const UnexpectedFailure('The catalog has no rest'));
    }
    // Rest has no tool, so its layers are the layers of the look.
    final layersResult = _layers.layersFor(params.look, idle);
    final layers = layersResult.toNullable();
    if (layers == null) return left(layersResult.getLeft().toNullable()!);
    final clips = _resident.clips(tired: params.tired);
    final reader = LayerArtReader(_repository);

    final arts = <PlayerLayerArt>[];
    for (final layer in layers) {
      final read = await reader.read(layer, clips, catalog);
      final art = read.toNullable();
      if (art == null) return left(read.getLeft().toNullable()!);
      arts.add(art);
    }
    return right(
      PlayerLookArt(look: params.look, tired: params.tired, layers: arts),
    );
  }
}
