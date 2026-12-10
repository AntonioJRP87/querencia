import 'package:flutter/widgets.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/error_page.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

/// The screen that says the test map could not be opened.
///
/// When the map does not follow the rules, or the art of a model is not right,
/// and [showTechnicalDetails] is set
/// (the dev flavor), it lists every issue as «file · layer · reason». In any
/// other case it shows the generic error, with nothing technical.
class MapErrorView extends StatelessWidget {
  /// Creates the screen for [failure].
  const MapErrorView({
    required this.failure,
    this.showTechnicalDetails = false,
    super.key,
  });

  /// What went wrong.
  final Failure failure;

  /// Whether to list the technical details of an invalid map.
  final bool showTechnicalDetails;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final problem = failure;

    if (problem is DesignDataFailure && showTechnicalDetails) {
      return ErrorPage(
        title: texts.errorMapTitle,
        message: texts.errorMapBody,
        details: [
          for (final issue in problem.issues)
            // gen-l10n sorts the parameters by name: (field, file, reason).
            texts.errorDesignDataItem(
              issue.path.isEmpty ? texts.errorDesignDataWholeFile : issue.path,
              issue.file,
              issue.reason,
            ),
        ],
      );
    }
    // The art of a model that is not right (dev flavor): the model is named
    // and what is wrong with it is the detail.
    if (problem is AnimalArtFailure && showTechnicalDetails) {
      return ErrorPage(
        title: texts.errorArtTitle,
        message: texts.errorArtBody(problem.model),
        details: [problem.detail],
      );
    }
    return ErrorPage(
      title: texts.errorGenericTitle,
      message: texts.errorGenericBody,
    );
  }
}
