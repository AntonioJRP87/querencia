import 'package:get_it/get_it.dart';
import 'package:querencia/core/config/flavor_extensions.dart';

/// The [FlavorExtensions] registered in [container], or none if the flavor
/// registered none (prod).
FlavorExtensions flavorExtensionsOf(GetIt container) =>
    container.isRegistered<FlavorExtensions>()
    ? container<FlavorExtensions>()
    : const FlavorExtensions();
