import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/error_page.dart';
import 'package:querencia/core/ui/safe_zone.dart';

/// Shows the loading screen or an error screen until the game has started,
/// and only then the game itself ([child]).
///
/// It decides nothing: it shows what [StartupBloc] says.
class StartupGate extends StatelessWidget {
  /// Creates the gate in front of [child].
  const StartupGate({required this.child, super.key});

  /// The game, shown once it is ready.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StartupBloc, StartupState>(
      builder: (context, state) => switch (state) {
        StartupInProgress() => const _LoadingView(),
        StartupFailed(:final failure) => _FailureView(failure),
        StartupReady() => child ?? const SizedBox.shrink(),
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Scaffold(
      body: SafeZone(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.buttonGap),
                Text(
                  texts.startupLoading,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView(this.failure);

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // A database that cannot be opened or migrated is the same for the player:
    // their data is safe and untouched.
    final aboutTheGame =
        failure is StorageFailure || failure is MigrationFailure;

    return ErrorPage(
      title: aboutTheGame ? texts.errorStorageTitle : texts.errorGenericTitle,
      message: aboutTheGame ? texts.errorStorageBody : texts.errorGenericBody,
    );
  }
}
