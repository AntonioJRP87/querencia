import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

/// What the debug menu forces on what is seen (spec 009, RF-47): only the
/// light and the effects, never a weather day.
class WorldOverrides extends Equatable {
  /// Creates the forcing; a `null` value is not forced.
  const WorldOverrides({this.weather, this.season});

  /// Nothing forced.
  static const none = WorldOverrides();

  /// The weather that is seen, if forced.
  final Weather? weather;

  /// The season that is seen, if forced.
  final Season? season;

  @override
  List<Object?> get props => [weather, season];
}
