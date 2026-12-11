import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

/// The weather that is seen: the one before, the new one and how far the
/// fade from one to the other has gone (spec 009, RF-16).
class WeatherBlend extends Equatable {
  /// Creates the blend, [progress] from 0 (all [from]) to 1 (all [to]).
  const WeatherBlend(this.from, this.to, this.progress);

  /// A weather that is not changing.
  const WeatherBlend.still(Weather weather) : this(weather, weather, 1);

  /// The weather before the fade.
  final Weather from;

  /// The new weather: the one of the moment.
  final Weather to;

  /// How far the fade has gone, from 0 to 1.
  final double progress;

  @override
  List<Object?> get props => [from, to, progress];
}
