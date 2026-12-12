import 'package:flutter/services.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';

/// Reads the files of the art of the player from the app bundle: one folder,
/// `assets/player/`, with the JSON of each layer (`<model>.json`) and its
/// atlases.
class PlayerArtSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  PlayerArtSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Folder of the art in the app bundle.
  static const String folder = 'assets/player';

  /// Path of the JSON of [layer] in the bundle.
  static String sheetPath(PlayerLayer layer) => '$folder/${layer.modelId}.json';

  /// Path of the atlas [file] in the bundle.
  static String atlasPath(String file) => '$folder/$file';

  /// The text of the JSON of [layer]. Throws if it cannot be read.
  Future<String> readSheet(PlayerLayer layer) =>
      _bundle.loadString(sheetPath(layer));

  /// The bytes of the atlas [file]. Throws if it cannot be read.
  Future<Uint8List> readAtlas(String file) async {
    final data = await _bundle.load(atlasPath(file));
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
