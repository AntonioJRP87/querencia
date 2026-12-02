import 'package:equatable/equatable.dart';
import 'package:querencia/core/config/flavor.dart';

/// Configuration chosen by the entry point of each flavor.
class AppConfig extends Equatable {
  /// Creates the configuration of [flavor].
  const AppConfig(this.flavor);

  /// The flavor this app was started with.
  final Flavor flavor;

  /// Whether this is the dev flavor, with debugging tools.
  bool get isDev => flavor == Flavor.dev;

  @override
  List<Object?> get props => [flavor];
}
