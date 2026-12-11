import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';

/// Why a weather day cannot be asked for (spec 009, RF-27).
enum OutOfRangeReason {
  /// The weather day has not started yet.
  future,

  /// The day is before the weather day on which the game was created.
  beforeCreation,

  /// The day is further back than the days that are kept (60).
  tooOld,
}

/// The weather of [date] cannot be asked for: nothing was worked out or
/// stored (RF-27).
class OutOfRangeFailure extends Failure {
  /// Creates the failure.
  OutOfRangeFailure(this.date, this.reason)
    : super('The weather day $date is out of range (${reason.name})');

  /// The day asked for.
  final LocalDate date;

  /// Why it is out of range.
  final OutOfRangeReason reason;

  @override
  List<Object?> get props => [date, reason];
}

/// There is no game save, so there is no seed to work out the weather.
class MissingGameSaveFailure extends Failure {
  /// Creates the failure.
  const MissingGameSaveFailure() : super('There is no game save yet');
}
