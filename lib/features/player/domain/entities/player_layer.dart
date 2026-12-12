import 'package:equatable/equatable.dart';

/// The five kinds of layer of the player (spec 010).
enum LayerKind {
  /// The body, one per silhouette, tinted with the skin tone.
  body,

  /// The eyes and the mouth, one per silhouette, not tinted.
  features,

  /// An outfit, one per outfit and silhouette, not tinted.
  outfit,

  /// The hair with the eyebrows, one per hairstyle and silhouette, tinted
  /// with the hair colour.
  hair,

  /// A tool in the right hand, the same for both silhouettes, not tinted.
  tool,
}

/// A layer of the player: its [kind] and the exported model of its art.
///
/// The name of the model is made only here: `player-body-<silhouette>`,
/// `player-features-<silhouette>`, `player-outfit-<id>-<silhouette>`,
/// `player-hair-<id>-<silhouette>` and `player-tool-<id>`.
class PlayerLayer extends Equatable {
  const PlayerLayer._(this.kind, this.modelId);

  /// The body of [silhouette].
  const PlayerLayer.body(String silhouette)
    : this._(LayerKind.body, 'player-body-$silhouette');

  /// The eyes and mouth of [silhouette].
  const PlayerLayer.features(String silhouette)
    : this._(LayerKind.features, 'player-features-$silhouette');

  /// The outfit [id] on [silhouette].
  const PlayerLayer.outfit(String id, String silhouette)
    : this._(LayerKind.outfit, 'player-outfit-$id-$silhouette');

  /// The hairstyle [id] on [silhouette].
  const PlayerLayer.hair(String id, String silhouette)
    : this._(LayerKind.hair, 'player-hair-$id-$silhouette');

  /// The tool [id].
  const PlayerLayer.tool(String id) : this._(LayerKind.tool, 'player-tool-$id');

  /// The kind of layer.
  final LayerKind kind;

  /// The name of the exported model of the layer.
  final String modelId;

  @override
  List<Object?> get props => [kind, modelId];

  @override
  String toString() => modelId;
}
