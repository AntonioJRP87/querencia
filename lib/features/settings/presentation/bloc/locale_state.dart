import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

part 'locale_state.freezed.dart';

/// The language the game is shown in.
@freezed
abstract class LocaleState with _$LocaleState {
  /// Creates a state: the [locale] of the texts (Spanish or English) and the
  /// [choice] of the player, or null if they never chose and the language of
  /// the device is used.
  const factory LocaleState({
    required Locale locale,
    required AppLanguage? choice,
  }) = _LocaleState;
}
