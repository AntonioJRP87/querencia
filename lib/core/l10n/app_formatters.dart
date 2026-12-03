import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';

/// Formats dates, times and numbers for the active language.
///
/// Spanish writes the day first and uses 24 hours, with a dot between
/// thousands and a comma for decimals; English writes the month first, uses
/// AM and PM, and swaps the dot and the comma.
class AppFormatters {
  /// Creates the formatters of [locale].
  AppFormatters(Locale locale) : _locale = locale.toString();

  final String _locale;

  /// A date, such as `10/3/2026` (Spanish) or `3/10/2026` (English).
  String date(DateTime value) => DateFormat.yMd(_locale).format(value);

  /// A time of day, such as `13:05` (Spanish) or `1:05 PM` (English).
  String time(DateTime value) => DateFormat.jm(_locale).format(value);

  /// A date followed by the time of day.
  String dateTime(DateTime value) =>
      DateFormat.yMd(_locale).add_jm().format(value);

  /// A date followed by the time of day with its seconds, such as
  /// `10/3/2026 13:05:09`.
  String dateTimeWithSeconds(DateTime value) =>
      DateFormat.yMd(_locale).add_jms().format(value);

  /// A number with the grouping and decimal separators of the language.
  String number(num value) =>
      NumberFormat.decimalPattern(_locale).format(value);

  /// An amount of the money of the game: the formatted number followed by the
  /// translated word, such as `12.345 monedas`.
  String coins(AppLocalizations texts, int amount) =>
      texts.coinsAmount(number(amount));
}
