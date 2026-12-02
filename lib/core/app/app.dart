import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';
import 'package:querencia/core/ui/app_theme.dart';

/// Root widget: base theme, translations in the device language (Spanish or
/// English) and the [router].
class App extends StatelessWidget {
  /// Creates the app around [router].
  const App({required this.router, super.key});

  /// Navigation of the app.
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
    );
  }
}
