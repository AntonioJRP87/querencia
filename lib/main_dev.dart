import 'package:querencia/core/app/bootstrap.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/register_debug_tools.dart';
import 'package:querencia/features/farm/domain/untested.dart' as farm;

/// Entry point of the dev flavor: the app with the debugging tools.
Future<void> main() {
  farm.untested0();
  return bootstrap(const AppConfig(Flavor.dev), extra: [registerDebugTools]);
}
