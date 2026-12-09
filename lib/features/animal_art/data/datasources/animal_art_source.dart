import 'package:flutter/services.dart';

/// Reads the files of the exported art from the app bundle: for each model,
/// the folder `assets/sprites/<model>/` with its JSON and its atlases.
class AnimalArtSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  AnimalArtSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Folder of the art in the app bundle.
  static const String folder = 'assets/sprites';

  /// Path of the JSON of [model] in the bundle.
  static String sheetPath(String model) => '$folder/$model/$model.json';

  /// Path of the atlas [file] of [model] in the bundle.
  static String atlasPath(String model, String file) => '$folder/$model/$file';

  /// The text of the JSON of [model]. Throws if it cannot be read.
  Future<String> readSheet(String model) =>
      _bundle.loadString(sheetPath(model));

  /// The bytes of the atlas [file] of [model]. Throws if it cannot be read.
  Future<Uint8List> readAtlas(String model, String file) async {
    final data = await _bundle.load(atlasPath(model, file));
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
