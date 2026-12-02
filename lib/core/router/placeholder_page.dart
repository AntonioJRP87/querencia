import 'package:flutter/material.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/safe_zone.dart';

/// Provisional screen for routes whose feature does not exist yet.
class PlaceholderPage extends StatelessWidget {
  /// Creates the provisional screen.
  const PlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeZone(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(texts.appTitle, style: theme.titleLarge),
              Text(texts.placeholderComingSoon, style: theme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
