import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

part 'debug_menu_event.freezed.dart';

/// What the team can do from the debug menu.
@freezed
sealed class DebugMenuEvent with _$DebugMenuEvent {
  /// Run the game time at [speed] times the real one (x1, x60 or x1440).
  const factory DebugMenuEvent.speedSelected(int speed) = DebugSpeedSelected;

  /// Move the game time [days] days ahead.
  const factory DebugMenuEvent.daysSkipped(int days) = DebugDaysSkipped;

  /// Make the game believe it was last played [days] days ago; the next
  /// opening catches up with that time.
  const factory DebugMenuEvent.absenceSimulated(int days) =
      DebugAbsenceSimulated;

  /// Change the language of the game to [language].
  const factory DebugMenuEvent.languageSelected(AppLanguage language) =
      DebugLanguageSelected;
}
