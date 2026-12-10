import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/game/measure/scene_stats.dart';

/// The counter of the dev flavor over the big map (spec 008, RF-24): the
/// animals that are drawn out of the ones in the scene, the frames per second
/// and the milliseconds of a frame, and the memory of the atlases, with the
/// buttons that change the number of hens and the one that hides the data.
///
/// It only shows [stats] and tells the screen what was pressed: [hens] is the
/// number that the screen has now, and [maxHens] the most it allows.
class AnimalCounter extends StatefulWidget {
  /// Creates the counter.
  const AnimalCounter({
    required this.stats,
    required this.hens,
    required this.maxHens,
    required this.onHensChanged,
    super.key,
  });

  /// What the game says about itself.
  final ValueListenable<SceneStats> stats;

  /// How many hens there are now.
  final int hens;

  /// The most hens there can be.
  final int maxHens;

  /// Called with the number of hens that was asked for.
  final ValueChanged<int> onHensChanged;

  @override
  State<AnimalCounter> createState() => _AnimalCounterState();
}

class _AnimalCounterState extends State<AnimalCounter> {
  bool _shown = true;

  static const double _bytesInMegabyte = 1024 * 1024;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.paper,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_shown) ...[
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: ValueListenableBuilder<SceneStats>(
                  valueListenable: widget.stats,
                  builder: (context, stats, _) => Text(
                    // gen-l10n sorts the parameters by name: fps, mb, ms,
                    // total, visible.
                    texts.animalCounter(
                      stats.fps.toStringAsFixed(0),
                      (stats.textureBytes / _bytesInMegabyte).toStringAsFixed(
                        1,
                      ),
                      stats.frameMillis.toStringAsFixed(1),
                      stats.total,
                      stats.visible,
                    ),
                    style: style,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: texts.henCountFewer,
              color: AppColors.paper,
              icon: const Icon(Icons.remove),
              onPressed: widget.hens > 0
                  ? () => widget.onHensChanged(widget.hens - 1)
                  : null,
            ),
            IconButton(
              tooltip: texts.henCountMore,
              color: AppColors.paper,
              icon: const Icon(Icons.add),
              onPressed: widget.hens < widget.maxHens
                  ? () => widget.onHensChanged(widget.hens + 1)
                  : null,
            ),
          ],
          IconButton(
            tooltip: _shown ? texts.counterHide : texts.counterShow,
            color: AppColors.paper,
            icon: Icon(_shown ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _shown = !_shown),
          ),
        ],
      ),
    );
  }
}
