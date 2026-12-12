import 'package:equatable/equatable.dart';

/// What the player looks like (spec 010): the ids of its silhouette, skin
/// tone, hairstyle, hair colour and outfit in the catalog.
class PlayerLook extends Equatable {
  /// Creates the look.
  const PlayerLook({
    required this.silhouette,
    required this.skinTone,
    required this.hairstyle,
    required this.hairColor,
    required this.outfit,
  });

  /// The id of the silhouette.
  final String silhouette;

  /// The id of the skin tone.
  final String skinTone;

  /// The id of the hairstyle.
  final String hairstyle;

  /// The id of the hair colour.
  final String hairColor;

  /// The id of the outfit.
  final String outfit;

  /// The same look with the parts given changed.
  PlayerLook copyWith({
    String? silhouette,
    String? skinTone,
    String? hairstyle,
    String? hairColor,
    String? outfit,
  }) => PlayerLook(
    silhouette: silhouette ?? this.silhouette,
    skinTone: skinTone ?? this.skinTone,
    hairstyle: hairstyle ?? this.hairstyle,
    hairColor: hairColor ?? this.hairColor,
    outfit: outfit ?? this.outfit,
  );

  @override
  List<Object?> get props => [
    silhouette,
    skinTone,
    hairstyle,
    hairColor,
    outfit,
  ];
}
