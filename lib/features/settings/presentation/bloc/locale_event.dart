import 'package:equatable/equatable.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

/// What can happen to the language of the game.
sealed class LocaleEvent extends Equatable {
  const LocaleEvent();

  @override
  List<Object?> get props => [];
}

/// The app started: read the language the player chose, if any.
class LocaleStarted extends LocaleEvent {
  /// Creates the event.
  const LocaleStarted();
}

/// The player chose a language.
class LocaleChanged extends LocaleEvent {
  /// Creates the event for [language].
  const LocaleChanged(this.language);

  /// The language the player chose.
  final AppLanguage language;

  @override
  List<Object?> get props => [language];
}
