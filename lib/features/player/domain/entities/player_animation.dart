/// The 18 animations of the player (spec 010): the 19 of section 13 of the
/// GDD without riding, which comes with the horse.
///
/// [wire] is the name of the animation in the design data and in the
/// exported art.
enum PlayerAnimation {
  /// Standing still (loop).
  idle('idle'),

  /// Walking (loop).
  walk('walk'),

  /// Running (loop).
  run('run'),

  /// Walking without energy (loop).
  walkTired('walk-tired'),

  /// Sleeping (loop).
  sleep('sleep'),

  /// Digging, with the hoe or the spade (once).
  dig('dig'),

  /// Sowing (once).
  sow('sow'),

  /// Watering, with the watering can (once).
  water('water'),

  /// Harvesting, with the sickle (once).
  harvest('harvest'),

  /// Gathering, with the basket (once).
  gather('gather'),

  /// Milking, with the bucket (once).
  milk('milk'),

  /// Shearing, with the shears (once).
  shear('shear'),

  /// Brushing an animal, with the brush (once).
  brush('brush'),

  /// Petting an animal (once).
  pet('pet'),

  /// Cooking (once).
  cook('cook'),

  /// Eating (once).
  eat('eat'),

  /// The gesture of talking (once).
  talk('talk'),

  /// Celebrating (once).
  celebrate('celebrate');

  const PlayerAnimation(this.wire);

  /// The name of the animation in the design data and in the art.
  final String wire;

  /// The animation called [wire] in the data, or `null` if there is none.
  static PlayerAnimation? fromWire(String wire) {
    for (final animation in values) {
      if (animation.wire == wire) return animation;
    }
    return null;
  }
}
