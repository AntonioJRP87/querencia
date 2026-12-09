/// The eight directions an animal can face on the screen, as the sprite
/// export names them, starting at the one that looks at the camera and going
/// clockwise on the screen.
enum AnimalFacing {
  /// Towards the camera (down the screen).
  s,

  /// Down and to the left.
  sw,

  /// To the left.
  w,

  /// Up and to the left.
  nw,

  /// Away from the camera (up the screen).
  n,

  /// Up and to the right.
  ne,

  /// To the right.
  e,

  /// Down and to the right.
  se,
}
