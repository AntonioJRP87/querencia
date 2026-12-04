---
name: feature-flame
description: Úsala al planificar o escribir código de lib/game (juegos y componentes Flame, entrada táctil, cámara) y su conexión con el dominio, get_it y assets/data. Modelo - la spec 004 (controles y cámara).
---
# Feature Flame (lib/game)

Referencia real: spec 004 (`lib/game/controls`, `lib/game/map`, `lib/features/controls`, `lib/features/camera`).
Principio: **Flame solo pinta y une**. Las reglas (qué significa un dedo, velocidades, caminos,
colisiones) viven en `domain`; el juego las enlaza con los fotogramas, los punteros y los componentes.

## Dónde va cada cosa
- `lib/game/<área>/<x>_game.dart`: el juego (un `FlameGame`). Los de mapa heredan de `MapSceneGame`
  (`lib/game/map/map_scene_game.dart`: suelo Tiled, objetos, proyección; gancho `onSceneLoaded` y `placeCamera`).
  Ej.: `ControlsGame extends MapSceneGame`.
- `lib/game/<área>/components/*_component.dart`: componentes. Cada uno sabe dónde está y qué se dibuja, no qué
  hace el jugador con ello. Ej.: `FloatingJoystickComponent` expone `show/move/release` y `reading`; quien lo
  lee decide qué hace el jugador.
- `lib/features/<f>/domain`: entidades, servicios puros (sin Flame ni Flutter) y casos de uso. Ej.:
  `TouchClassifier`, `JoystickModel`, `MovementMapper`, `Pathfinder`, `RouteFollower`, `FindPath`.
- `lib/features/<f>/presentation`: Bloc de la pantalla (solo Bloc, nunca Cubit), página y widgets que
  alojan el juego (`ControlsGameView` crea el juego UNA vez en `late final`; `TouchSurface` le da los punteros).
- Entradas a dominio desde Flame: importar solo `domain` (entidades, servicios, casos de uso). Nunca `data`,
  Drift, fuentes de JSON ni `AssetBundle` de reglas desde `lib/game`.

## Entrada táctil
- Flame no distingue toque corto de mantener como pide el GDD (200 ms, 8 dp): el widget `TouchSurface`
  (`Listener`) pasa punteros crudos al juego: `pointerDown(id, canvasPos)`, `pointerMove`, `pointerUp`,
  `pointerCancel`.
- El juego los traduce con un servicio de dominio (`TouchClassifier`) a eventos explícitos
  (`JoystickShown`, `JoystickMoved`, `JoystickReleased`, `ShortTap`, `TouchIgnored`) y los despacha en un
  `switch` exhaustivo (`_handle`). El tiempo del clasificador entra por `_classifier.tick(dt)`.
- Un solo dedo cada vez; ignorar punteros antes de `_ready`; el último gesto gana (contador `_gesture`);
  `lifecycleStateChange` != resumed y `pointerCancel` paran todo (`_stopEverything`).

## Hablar con los casos de uso (asíncronos) desde un frame síncrono
- Un caso de uso devuelve `Future<Either<Failure, T>>`; se llama con `unawaited(...)` y se procesa con
  `result.match(onFailure, onSuccess)`.
- Una sola llamada en vuelo (`_busy`); el tiempo de los fotogramas intermedios se acumula (`_carry`) y se suma
  al siguiente. Contador `_working` + `settled()` para que los tests esperen.
- Comprobar `generation != _gesture` tras el `await`: algo posterior ya decidió, descartar el resultado.
- Los fallos esperables no son errores (`OutsideMapFailure` se ignora, `NoPathFailure` -> `logger.info`);
  los inesperados van a `logger.error`. Nunca excepciones hacia el frame.

## Tiempo
- Un componente o juego NUNCA llama a `DateTime.now()`: usa el `dt` de `update(double dt)` (convertido a
  `Duration`). Si hace falta hora de juego, se inyecta `GameClock` (`lib/core/time`). El tiempo real solo
  existe en `core/time`.

## Valores ajustables
- Tiempos, velocidades, tamaños en dp, distancias van en `assets/data/*.json` (ej. `controls_rules.json`,
  `camera_rules.json`, `map_rules.json`), nunca fijos en Flame.
- Cadena: JSON -> `*RulesSource` (data; valida todo y devuelve `Either<Failure, Rules>`; reglas inválidas =
  error de configuración, no pantalla en blanco) -> `*Repository` -> caso de uso (`LoadControlsSetup`) ->
  entidad inmutable `ControlsRules`/`ControlsSetup` (freezed) -> constructor del juego (`setup:`).
- El juego recibe el `setup` ya validado; los servicios de dominio reciben las reglas en su constructor
  (`TouchClassifier(setup.controls)`).

## Registro en get_it (lib/core/di)
- Un `register_<feature>.dart` por feature, con `registerLazySingleton` para fuentes, repositorio y casos de
  uso, y `registerFactory` para el Bloc de la pantalla. Ej.: `register_controls_test.dart`.
- El juego Flame NO se registra: lo crea el widget de la pantalla con lo que da el Bloc. Un caso de uso que
  necesita reglas aún sin cargar (`FindPath`) tampoco: cada juego crea el suyo (`findPath ?? FindPath(setup.controls)`).
- Cosas solo de desarrollo se registran desde `registerDebugTools` (el prod no las contiene).
- Tocar `core/` (di, router) exige preguntar antes (CLAUDE.md).

## Ejemplo (de `ControlsGame`)
```dart
case ShortTap(:final position):
  _tapOnCanvas(position);          // pantalla -> mundo -> punto del mapa (tiles)
...
Future<void> tapToGo(MapPoint tapped, {MapPoint? objectBase}) async {
  _working++;
  try {
    final generation = _gesture;
    final result = await _findPath(FindPathParams(
      map: map, from: player.base, tapped: tapped, tappedObjectBase: objectBase));
    if (generation != _gesture) return;   // un gesto posterior ya decidió
    result.match(_onFindPathFailure, _startRoute);
  } finally {
    _working--;
  }
}
```
El juego solo convierte coordenadas y aplica la ruta; `FindPath` decide el camino.

## Checklist
- [ ] Sin lógica de negocio en el juego ni en componentes; sin imports de `data`.
- [ ] Sin `DateTime.now()`; el tiempo viene de `dt` o de `GameClock`.
- [ ] Cada número de diseño está en `assets/data/*.json` y validado en su `*RulesSource`.
- [ ] Constructor con dependencias inyectables (casos de uso, `AssetBundle`, logger) para poder testear.
- [ ] Los widgets que alojan el juego lo crean una vez; el Bloc es Bloc, no Cubit.
- [ ] Textos visibles en ARB (es, en); mapas Tiled según CLAUDE.md.
- [ ] Probado en emulador en horizontal.
