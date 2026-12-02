import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';
import 'package:querencia/features/settings/domain/usecases/get_language.dart';
import 'package:querencia/features/settings/domain/usecases/save_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_event.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_state.dart';

export 'package:querencia/features/settings/presentation/bloc/locale_event.dart';
export 'package:querencia/features/settings/presentation/bloc/locale_state.dart';

/// Decides the language of the game and keeps the player's choice.
///
/// Without a saved choice the game uses the language of the device when it is
/// Spanish or English, and English otherwise. A saved choice always wins.
/// Changing the language switches the texts at once and saves the choice; if
/// saving fails the language stays switched for the session and the error is
/// logged.
class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  /// Creates the bloc. `deviceLocale` gives the language of the device.
  LocaleBloc({
    required this._getLanguage,
    required this._saveLanguage,
    required this._logger,
    required Locale Function() deviceLocale,
  }) : _deviceState = _stateForDevice(deviceLocale),
       super(_stateForDevice(deviceLocale)) {
    on<LocaleStarted>(_onStarted);
    on<LocaleChanged>(_onChanged);
  }

  final GetLanguage _getLanguage;
  final SaveLanguage _saveLanguage;
  final AppLogger _logger;
  final LocaleState _deviceState;

  static LocaleState _stateForDevice(Locale Function() deviceLocale) =>
      LocaleState(
        locale: resolveAppLocale(
          deviceLocale(),
          AppLocalizations.supportedLocales,
        ),
        choice: null,
      );

  Future<void> _onStarted(
    LocaleStarted event,
    Emitter<LocaleState> emit,
  ) async {
    final result = await _getLanguage(const NoParams());
    result.match(
      (failure) => _logger.error(
        'The language choice cannot be read',
        error: failure.cause ?? failure,
      ),
      (choice) {
        final next = choice == null
            ? _deviceState
            : LocaleState(locale: Locale(choice.code), choice: choice);
        if (next != state) emit(next);
      },
    );
  }

  Future<void> _onChanged(
    LocaleChanged event,
    Emitter<LocaleState> emit,
  ) async {
    if (state.choice == event.language) return;

    emit(
      LocaleState(locale: Locale(event.language.code), choice: event.language),
    );

    final result = await _saveLanguage(event.language);
    result.match(
      (failure) => _logger.error(
        'The language choice cannot be saved',
        error: failure.cause ?? failure,
      ),
      (_) {},
    );
  }
}
