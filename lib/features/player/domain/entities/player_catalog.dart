import 'package:equatable/equatable.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

/// A colour of 8 bits per channel.
class Rgb extends Equatable {
  /// Creates the colour from its channels, from 0 to 255.
  const Rgb(this.r, this.g, this.b);

  /// Red, from 0 to 255.
  final int r;

  /// Green, from 0 to 255.
  final int g;

  /// Blue, from 0 to 255.
  final int b;

  @override
  List<Object?> get props => [r, g, b];
}

/// A ramp of colour (spec 010): from 3 to 5 colours, evenly spaced from the
/// darkest grey to the lightest, that turn the grey of a layer into a colour
/// and keep its shading. Every skin tone and every hair colour is one.
class ColorRamp extends Equatable {
  /// Creates the ramp [id] with its [colors], from dark to light.
  const ColorRamp({required this.id, required this.colors});

  /// The id of the skin tone or of the hair colour.
  final String id;

  /// The colours, from the one of black to the one of white.
  final List<Rgb> colors;

  @override
  List<Object?> get props => [id, colors];
}

/// How an animation of the player is played (spec 010, RF-2).
class PlayerAnimationSpec extends Equatable {
  /// Creates the spec.
  const PlayerAnimationSpec({
    required this.animation,
    required this.seconds,
    required this.loop,
    required this.tools,
  });

  /// The animation.
  final PlayerAnimation animation;

  /// How long one cycle (a loop) or the whole animation (once) lasts.
  final double seconds;

  /// Whether it repeats while its state lasts; if not, it plays once and the
  /// player goes back to rest.
  final bool loop;

  /// The tools that can be in the hand, the one by default first. Empty when
  /// the animation has none.
  final List<String> tools;

  /// Its frames at [fps] frames per second.
  int frames(int fps) => (seconds * fps).round();

  /// The tool in the hand when no other is asked for, or `null`.
  String? get defaultTool => tools.isEmpty ? null : tools.first;

  @override
  List<Object?> get props => [animation, seconds, loop, tools];
}

/// Everything the player can look like and do (design data
/// `player_catalog.json`, spec 010). The texts of each option are in the ARB
/// files, by its id.
class PlayerCatalog extends Equatable {
  /// Creates the catalog.
  const PlayerCatalog({
    required this.fps,
    required this.silhouettes,
    required this.skinTones,
    required this.hairstyles,
    required this.hairColors,
    required this.outfits,
    required this.tools,
    required this.animations,
    required this.defaultLook,
  });

  /// Frames per second of every animation.
  final int fps;

  /// The ids of the silhouettes.
  final List<String> silhouettes;

  /// The skin tones, each one a ramp.
  final List<ColorRamp> skinTones;

  /// The ids of the hairstyles.
  final List<String> hairstyles;

  /// The hair colours, each one a ramp.
  final List<ColorRamp> hairColors;

  /// The ids of the outfits.
  final List<String> outfits;

  /// The ids of the tools.
  final List<String> tools;

  /// How each animation is played.
  final List<PlayerAnimationSpec> animations;

  /// The look of the player while there is no character (until QUER-46).
  final PlayerLook defaultLook;

  /// The spec of [animation], or `null` if the catalog does not have it.
  PlayerAnimationSpec? specOf(PlayerAnimation animation) {
    for (final spec in animations) {
      if (spec.animation == animation) return spec;
    }
    return null;
  }

  /// The ramp of the skin tone [id], or `null`.
  ColorRamp? skinToneRamp(String id) => _rampOf(skinTones, id);

  /// The ramp of the hair colour [id], or `null`.
  ColorRamp? hairColorRamp(String id) => _rampOf(hairColors, id);

  static ColorRamp? _rampOf(List<ColorRamp> ramps, String id) {
    for (final ramp in ramps) {
      if (ramp.id == id) return ramp;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    fps,
    silhouettes,
    skinTones,
    hairstyles,
    hairColors,
    outfits,
    tools,
    animations,
    defaultLook,
  ];
}
