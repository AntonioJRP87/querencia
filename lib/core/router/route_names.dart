/// Constant names of every route, used to navigate without loose strings.
abstract final class RouteNames {
  /// Loading screen.
  static const String loading = 'loading';

  /// Main menu.
  static const String menu = 'menu';

  /// Character creation.
  static const String createCharacter = 'createCharacter';

  /// Choice of the puppy.
  static const String choosePuppy = 'choosePuppy';

  /// The game itself. Panels over the game are its children.
  static const String game = 'game';

  /// Notebook.
  static const String notebook = 'notebook';

  /// Map.
  static const String map = 'map';

  /// Settings.
  static const String settings = 'settings';

  /// Credits.
  static const String credits = 'credits';

  /// Provisional start screen used to check the base of the project.
  static const String homeTest = 'homeTest';

  /// Debug menu of the dev flavor.
  static const String debug = 'debug';

  /// Test map of the dev flavor.
  static const String mapTest = 'mapTest';

  /// Big test map with the controls of the dev flavor.
  static const String controlsTest = 'controlsTest';

  /// Backpack panel over the game.
  static const String backpack = 'backpack';

  /// Profiles panel over the game.
  static const String profiles = 'profiles';

  /// Shop panel over the game.
  static const String shop = 'shop';

  /// Every route name.
  static const List<String> all = [
    loading,
    menu,
    createCharacter,
    choosePuppy,
    game,
    notebook,
    map,
    settings,
    credits,
    homeTest,
    backpack,
    profiles,
    shop,
  ];
}

/// Paths of the routes. Panels over the game are relative to [game].
abstract final class RoutePaths {
  /// Path of [RouteNames.loading].
  static const String loading = '/loading';

  /// Path of [RouteNames.menu].
  static const String menu = '/menu';

  /// Path of [RouteNames.createCharacter].
  static const String createCharacter = '/create-character';

  /// Path of [RouteNames.choosePuppy].
  static const String choosePuppy = '/choose-puppy';

  /// Path of [RouteNames.game].
  static const String game = '/game';

  /// Path of [RouteNames.notebook].
  static const String notebook = '/notebook';

  /// Path of [RouteNames.map].
  static const String map = '/map';

  /// Path of [RouteNames.settings].
  static const String settings = '/settings';

  /// Path of [RouteNames.credits].
  static const String credits = '/credits';

  /// Path of [RouteNames.homeTest].
  static const String homeTest = '/home-test';

  /// Path of [RouteNames.debug]; only the dev flavor has this route.
  static const String debug = '/debug';

  /// Path of [RouteNames.mapTest]; only the dev flavor has this route.
  static const String mapTest = '/map-test';

  /// Path of [RouteNames.controlsTest]; only the dev flavor has this route.
  static const String controlsTest = '/controls-test';

  /// Path of [RouteNames.backpack], relative to [game].
  static const String backpack = 'backpack';

  /// Path of [RouteNames.profiles], relative to [game].
  static const String profiles = 'profiles';

  /// Path of [RouteNames.shop], relative to [game].
  static const String shop = 'shop';
}
