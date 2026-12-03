import 'package:querencia/core/app/bootstrap.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/register_debug_tools.dart';

/// Entry point of the dev flavor: the app with the debugging tools.
Future<void> main() =>
    bootstrap(const AppConfig(Flavor.dev), extra: [registerDebugTools]);
