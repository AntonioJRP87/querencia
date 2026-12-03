import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

part 'locale_event.freezed.dart';

/// What can happen to the language of the game.
@freezed
sealed class LocaleEvent with _$LocaleEvent {
  /// The app started: read the language the player chose, if any.
  const factory LocaleEvent.started() = LocaleStarted;

  /// The player chose a [language].
  const factory LocaleEvent.changed(AppLanguage language) = LocaleChanged;
}
