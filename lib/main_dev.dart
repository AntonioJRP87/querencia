import 'package:querencia/core/app/bootstrap.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';

/// Entry point of the dev flavor.
Future<void> main() => bootstrap(const AppConfig(Flavor.dev));
