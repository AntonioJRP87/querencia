/// The languages of the game.
enum AppLanguage {
  /// Spanish.
  es('es'),

  /// English.
  en('en');

  const AppLanguage(this.code);

  /// The language code, as it is stored.
  final String code;

  /// The language with the given [code], or null for no code or one that is
  /// not a language of the game (which counts as no choice).
  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}
