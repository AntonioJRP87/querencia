import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

/// Root widget: base theme, translations and the [router].
///
/// With a [localeBloc] the language is the one the bloc decides (the saved
/// choice, or the device language) and it changes at once when the bloc says
/// so, without recreating the app. Without it the app follows the device.
class App extends StatelessWidget {
  /// Creates the app around [router].
  const App({required this.router, this.localeBloc, super.key});

  /// Navigation of the app.
  final GoRouter router;

  /// Decides the language, if the app is given one.
  final LocaleBloc? localeBloc;

  @override
  Widget build(BuildContext context) {
    final bloc = localeBloc;
    if (bloc == null) return _AppView(router: router);

    return BlocProvider.value(
      value: bloc,
      child: BlocBuilder<LocaleBloc, LocaleState>(
        builder: (context, state) =>
            _AppView(router: router, locale: state.locale),
      ),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView({required this.router, this.locale});

  final GoRouter router;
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
    );
  }
}
