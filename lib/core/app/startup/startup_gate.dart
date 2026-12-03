import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/error_page.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

/// Shows the loading screen or an error screen until the game has started,
/// and only then the game itself ([child]).
///
/// It decides nothing: it shows what [StartupBloc] says. When the design data
/// is not valid it lists every issue if [showTechnicalDetails] is set (the
/// dev flavor) and shows the generic error otherwise.
class StartupGate extends StatelessWidget {
  /// Creates the gate in front of [child].
  const StartupGate({
    required this.child,
    this.showTechnicalDetails = false,
    super.key,
  });

  /// Whether to list the technical details of a design data failure.
  final bool showTechnicalDetails;

  /// The game, shown once it is ready.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StartupBloc, StartupState>(
      builder: (context, state) => switch (state) {
        StartupInProgress() => const _LoadingView(),
        StartupFailed(:final failure) => _FailureView(
          failure,
          showTechnicalDetails: showTechnicalDetails,
        ),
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
  const _FailureView(this.failure, {required this.showTechnicalDetails});

  final Failure failure;
  final bool showTechnicalDetails;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final designData = failure;
    if (designData is DesignDataFailure && showTechnicalDetails) {
      return ErrorPage(
        title: texts.errorDesignDataTitle,
        message: texts.errorDesignDataBody,
        details: [
          for (final issue in designData.issues)
            // gen-l10n sorts the parameters by name: (field, file, reason).
            texts.errorDesignDataItem(
              issue.path.isEmpty ? texts.errorDesignDataWholeFile : issue.path,
              issue.file,
              issue.reason,
            ),
        ],
      );
    }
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
