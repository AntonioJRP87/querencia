import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/app/startup/startup_gate.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

/// Root widget: base theme, translations and the [router].
///
/// With a [localeBloc] the language is the one the bloc decides (the saved
/// choice, or the device language) and it changes at once when the bloc says
/// so, without recreating the app. With a [startupBloc] the loading or error
/// screen is shown until the game has started. Without them the app follows
/// the device and shows the game at once.
class App extends StatelessWidget {
  /// Creates the app around [router].
  const App({
    required this.router,
    this.localeBloc,
    this.startupBloc,
    super.key,
  });

  /// Navigation of the app.
  final GoRouter router;

  /// Decides the language, if the app is given one.
  final LocaleBloc? localeBloc;

  /// Starts the game and says how far it got, if the app is given one.
  final StartupBloc? startupBloc;

  @override
  Widget build(BuildContext context) {
    final locale = localeBloc;
    final startup = startupBloc;
    final gated = startup != null;

    Widget app = locale == null
        ? _AppView(router: router, gated: gated)
        : BlocProvider.value(
            value: locale,
            child: BlocBuilder<LocaleBloc, LocaleState>(
              builder: (context, state) => _AppView(
                router: router,
                locale: state.locale,
                gated: gated,
              ),
            ),
          );
    if (startup != null) {
      app = BlocProvider.value(value: startup, child: app);
    }
    return app;
  }
}

class _AppView extends StatelessWidget {
  const _AppView({required this.router, required this.gated, this.locale});

  final GoRouter router;
  final bool gated;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light,
      locale: locale,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      builder: gated ? (context, child) => StartupGate(child: child) : null,
    );
  }
}
