import 'dart:ui';

/// Picks the app language from the device language.
///
/// Spanish devices get Spanish and everything else, including a missing
/// locale, gets English. The country is ignored.
Locale resolveAppLocale(Locale? device, Iterable<Locale> supported) {
  const fallback = Locale('en');
  if (device == null) return fallback;
  for (final locale in supported) {
    if (locale.languageCode == device.languageCode) return locale;
  }
  return fallback;
}
