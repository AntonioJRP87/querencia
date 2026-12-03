import 'package:flutter/material.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/safe_zone.dart';

/// A screen that tells the player something went wrong.
///
/// It only shows what it is given: a [title], a [message] and, for the team,
/// optional [details] with one line each. It can be scrolled when the texts do
/// not fit, for example with a large text size.
class ErrorPage extends StatelessWidget {
  /// Creates the screen.
  const ErrorPage({
    required this.title,
    required this.message,
    this.details = const [],
    super.key,
  });

  /// What went wrong, in one line.
  final String title;

  /// What it means for the player and what to do.
  final String message;

  /// Technical lines for the team; none for the player.
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeZone(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: text.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.buttonGap),
                Text(
                  message,
                  style: text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (details.isNotEmpty)
                  const SizedBox(height: AppSpacing.buttonGap),
                for (final detail in details)
                  Text(
                    detail,
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
