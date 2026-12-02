import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

/// The language the game is shown in.
class LocaleState extends Equatable {
  /// Creates a state.
  const LocaleState({required this.locale, required this.choice});

  /// The language of the texts: Spanish or English.
  final Locale locale;

  /// The language the player chose, or null if they never did and the
  /// language of the device is used.
  final AppLanguage? choice;

  @override
  List<Object?> get props => [locale, choice];
}
