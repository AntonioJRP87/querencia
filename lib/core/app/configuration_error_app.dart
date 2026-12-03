import 'package:flutter/material.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/core/ui/error_page.dart';

/// What the app shows when it cannot even be set up, for example because
/// `time_rules.json` is not valid: a generic error, with the technical
/// [details] on the lines below it only when they are given (the dev flavor).
///
/// It does not need the router, the blocs or the database, which are what
/// failed.
class ConfigurationErrorApp extends StatelessWidget {
  /// Creates the app. [details] are lines for the team; none for the player.
  const ConfigurationErrorApp({this.details = const [], super.key});

  /// Technical lines for the team, none in prod.
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      home: Builder(
        builder: (context) {
          final texts = AppLocalizations.of(context);
          return ErrorPage(
            title: texts.errorGenericTitle,
            message: texts.errorGenericBody,
            details: details,
          );
        },
      ),
    );
  }
}
