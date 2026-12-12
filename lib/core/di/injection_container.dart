import 'package:get_it/get_it.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/di/register_core.dart';
import 'package:querencia/core/di/register_design_data.dart';
import 'package:querencia/core/di/register_home_test.dart';
import 'package:querencia/core/di/register_player.dart';
import 'package:querencia/core/di/register_session.dart';
import 'package:querencia/core/di/register_settings.dart';
import 'package:querencia/core/di/register_world_time.dart';

/// The single dependency container of the app.
///
/// Services are lazy singletons and Blocs are factories.
final GetIt getIt = GetIt.instance;

/// A registration function for one feature, or for debugging tools.
typedef Registration = void Function(GetIt container);

/// Registers the core, world time, session, design data, settings, test
/// screen and player dependencies and
/// then every [extra] registration, and waits for the ones that load
/// asynchronously.
///
/// Each feature has its own `register<Feature>` function in `core/di`. The
/// [extra] registrations are for what only some entry points need, such as the
/// debugging tools of the dev flavor.
Future<void> configureDependencies(
  AppConfig config, {
  List<Registration> extra = const [],
}) async {
  registerCore(getIt, config);
  registerWorldTime(getIt);
  registerSession(getIt);
  registerDesignData(getIt);
  registerSettings(getIt);
  registerHomeTest(getIt);
  // Before the extra registrations: the controls test of dev uses it.
  registerPlayer(getIt);
  for (final register in extra) {
    register(getIt);
  }
  // The time rules and the world time rules are loaded asynchronously; wait
  // until they are ready.
  await getIt.allReady();
}

/// Empties the container. Tests call it to start from a clean state.
Future<void> resetDependencies() => getIt.reset();
