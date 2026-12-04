/// Where the texts of the action button are looked up by their key and
/// language (the translation files, in the app). The domain only needs to
/// know whether a text exists and how long it is.
// A named single-method contract is the point: the use case depends on it.
// ignore: one_member_abstracts
abstract interface class ActionTextCatalog {
  /// The text for [key] in the language [languageCode] (`es`, `en`), or null
  /// if there is none.
  Future<String?> textOf({required String key, required String languageCode});
}
