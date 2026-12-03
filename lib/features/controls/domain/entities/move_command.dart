import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/controls/domain/entities/movement_state.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

part 'move_command.freezed.dart';

/// What the player is asked to do: which way (on the screen), at which speed
/// and in which [MovementState].
@freezed
abstract class MoveCommand with _$MoveCommand {
  /// Creates the command.
  const factory MoveCommand({
    required ScreenPoint direction,
    required MovementState state,
    required double tilesPerSecond,
  }) = _MoveCommand;

  const MoveCommand._();

  /// Not moving: no direction and no speed.
  static const MoveCommand idle = MoveCommand(
    direction: ScreenPoint(x: 0, y: 0),
    state: MovementState.idle,
    tilesPerSecond: 0,
  );
}
