import 'dart:typed_data';
import 'dart:ui' as ui;

/// An atlas whose PNG could not be decoded.
class AtlasLoadException implements Exception {
  /// Creates the exception for the atlas called [atlas].
  const AtlasLoadException(this.atlas, this.cause);

  /// File name of the atlas that failed.
  final String atlas;

  /// What the decoder said.
  final Object cause;

  @override
  String toString() => 'AtlasLoadException: $atlas ($cause)';
}

/// Decodes the atlases of the art, counts the memory they take and frees them
/// (spec 008, RF-22, RF-23 and RF-27).
///
/// The memory is the estimate of the definitions: width x height x 4 bytes per
/// atlas, which is what the GPU keeps once it is decoded. The game that owns
/// the loader calls [dispose] when it leaves the map.
class AtlasLoader {
  final Map<String, ui.Image> _images = {};

  /// Atlases that are loaded now.
  int get count => _images.length;

  /// Bytes the loaded atlases take: width x height x 4 of each one.
  int get bytes => _images.values.fold(
    0,
    (total, image) => total + image.width * image.height * 4,
  );

  /// Decodes the PNG of each atlas, by file name, and keeps the images.
  ///
  /// An atlas that is already loaded is not decoded again. If one PNG cannot
  /// be decoded, nothing of this call is kept and an [AtlasLoadException]
  /// names that atlas.
  Future<void> load(Map<String, Uint8List> pngs) async {
    final decoded = <String, ui.Image>{};
    try {
      for (final entry in pngs.entries) {
        if (_images.containsKey(entry.key)) continue;
        decoded[entry.key] = await _decode(entry.key, entry.value);
      }
    } on AtlasLoadException {
      for (final image in decoded.values) {
        image.dispose();
      }
      rethrow;
    }
    _images.addAll(decoded);
  }

  /// The image of the atlas called [name]; a [StateError] if it is not loaded.
  ui.Image image(String name) {
    final image = _images[name];
    if (image == null) {
      throw StateError('The atlas $name is not loaded.');
    }
    return image;
  }

  /// Frees every image. It can be called more than once.
  void dispose() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  Future<ui.Image> _decode(String name, Uint8List png) async {
    try {
      final codec = await ui.instantiateImageCodec(png);
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } on Exception catch (error) {
      throw AtlasLoadException(name, error);
    }
  }
}
