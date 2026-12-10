import 'package:querencia/features/animal_art/domain/entities/animal_art_set.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/game/art/atlas_loader.dart';

/// The art of the animals that a game needs, ready to draw: what the rules say
/// about each animal, the frames of its model and the atlases decoded (spec
/// 008, RF-22).
///
/// Whoever creates it owns it: when the game is left, [dispose] frees the
/// atlases (RF-23).
class ArtBundle {
  /// Creates the bundle from the animals that were [set] and the [atlases]
  /// that hold their images.
  ArtBundle({required this.set, required this.atlases});

  /// Decodes the atlases of every animal in [set] and gives the bundle.
  ///
  /// An atlas that cannot be decoded throws an [AtlasLoadException] and keeps
  /// nothing decoded.
  static Future<ArtBundle> load(AnimalArtSet set) async {
    final atlases = AtlasLoader();
    try {
      for (final asset in set.assets.values) {
        await atlases.load(asset.atlasBytes);
      }
    } on AtlasLoadException {
      atlases.dispose();
      rethrow;
    }
    return ArtBundle(set: set, atlases: atlases);
  }

  /// The animals, as the loader left them.
  final AnimalArtSet set;

  /// The decoded atlases, by file name.
  final AtlasLoader atlases;

  /// The common rules of the animals.
  AnimalRules get rules => set.catalog.rules;

  /// Whether the art of the animal [id] was loaded.
  bool has(String id) => set.assets.containsKey(id);

  /// The art of the animal [id]; a [StateError] if it was not loaded.
  AnimalArtAsset asset(String id) {
    final found = set.assets[id];
    if (found == null) throw StateError('The art of $id was not loaded.');
    return found;
  }

  /// Frees the atlases.
  void dispose() => atlases.dispose();
}
