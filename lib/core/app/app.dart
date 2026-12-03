import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/app/lifecycle_observer.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/app/startup/startup_gate.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

/// Root widget: base theme, translations and the [router].
///
/// With a [localeBloc] the language is the one the bloc decides (the saved
/// choice, or the device language) and it changes at once when the bloc says
/// so, without recreating the app. With a [startupBloc] the loading or error
/// screen is shown until the game has started; once it is ready, the saved
/// language is read and, with an [autosaveBloc], the automatic saving starts.
/// The [autosaveBloc] also hears when the app goes to the background. Without
/// them the app follows the device and shows the game at once.
class App extends StatelessWidget {
  /// Creates the app around [router].
  const App({
    required this.router,
    this.localeBloc,
    this.startupBloc,
    this.autosaveBloc,
    this.showTechnicalDetails = false,
    this.aboveRouter,
    super.key,
  });

  /// Navigation of the app.
  final GoRouter router;

  /// Decides the language, if the app is given one.
  final LocaleBloc? localeBloc;

  /// Starts the game and says how far it got, if the app is given one.
  final StartupBloc? startupBloc;

  /// Saves the game now and then, if the app is given one.
  final AutosaveBloc? autosaveBloc;

  /// Whether an error screen shows technical details for the team (the dev
  /// flavor) or only a generic message for the player.
  final bool showTechnicalDetails;

  /// Wraps what a flavor adds above the router (the dev tools), available to
  /// every route and able to read the other blocs of the app.
  final Widget Function(Widget child)? aboveRouter;

  @override
  Widget build(BuildContext context) {
    final locale = localeBloc;
    final startup = startupBloc;
    final autosave = autosaveBloc;
    final gated = startup != null;

    Widget view({Locale? shown}) {
      final view = _AppView(
        router: router,
        gated: gated,
        showTechnicalDetails: showTechnicalDetails,
        locale: shown,
      );
      return aboveRouter?.call(view) ?? view;
    }

    var app = locale == null
        ? view()
        : BlocProvider.value(
            value: locale,
            child: BlocBuilder<LocaleBloc, LocaleState>(
              builder: (context, state) => view(shown: state.locale),
            ),
          );

    if (startup != null) {
      app = BlocProvider.value(
        value: startup,
        child: BlocListener<StartupBloc, StartupState>(
          listenWhen: (previous, current) => current is StartupReady,
          listener: (context, state) {
            // The database is open now, so what depends on it can start.
            locale?.add(const LocaleStarted());
            autosave?.add(const AutosaveStarted());
          },
          child: app,
        ),
      );
    }
    if (autosave != null) {
      app = BlocProvider.value(
        value: autosave,
        child: LifecycleObserver(child: app),
      );
    }
    return app;
  }
}

class _AppView extends StatelessWidget {
  const _AppView({
    required this.router,
    required this.gated,
    required this.showTechnicalDetails,
    this.locale,
  });

  final GoRouter router;
  final bool gated;
  final bool showTechnicalDetails;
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
      builder: gated
          ? (context, child) => StartupGate(
              showTechnicalDetails: showTechnicalDetails,
              child: child,
            )
          : null,
    );
  }
}
