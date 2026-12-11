# Tareas 009b — Tiempo y calendario: juego y capas
Estado: aprobadas (11 dic 2026).

- **Origen:** hija de specs/Estaciones/ (spec y plan aprobados el 11 dic 2026). Los RF, los RNF y las decisiones (D-n) son los de la spec y el plan maestros; no se copian aquí para que no se desincronicen.
- **Base:** la 009a, mergeada en develop (PR #36): dominio, datos, Drift v2, casos de uso, DI y `OpenSession`.
- **Apartados del plan que se implementan aquí:**
  - 2: Juego, Mapas que ya existen y la carga del setup en las pantallas de prueba;
  - 4.6: el controlador;
  - 8: juego y Bloc de las pantallas.
- **Lo demás va en la 009c** (specs/009c-tiempo-depuracion/tasks.md): textos, menú de depuración, medición, revisión de arte y cierre.
- **Rama:** feat/009b-tiempo-juego, desde develop.
- **Jira:**
  - historias QUER-40, 41 y 42, que siguen En curso;
  - subtareas QUER-173 (capa de luz), 175 (efectos de lluvia, nieve y niebla) y 181 (conexión con el servicio de tiempo).
- **Aprobado de antemano:**
  - `core/di` (registros de las pantallas y de world_time);
  - sin dependencias nuevas.
  - Para cualquier otro cambio en core/, preguntar antes.
- **Pendiente de la 009a:** ver el final del archivo.

- [x] **T1. `WorldTimeController`: condiciones de cada fotograma y días de clima.** RF-8, RF-28, RF-29, RF-39, RF-40, RF-41, RF-42, RF-44, RF-47
  - Hecho cuando:
    - Existe `lib/game/world_time/world_time_controller.dart`: un `Component` que no se dibuja. Recibe `WorldTimeSetup`, `GameClock` y `GetDisplayedWeatherDays`, e importa solo del dominio.
    - En cada `update` calcula `WorldConditions` con `WorldConditionsModel.at(clock.now(), …)` y `EffectMix`, y los expone para las capas (`shown`).
    - Cuando `weatherDateOf(now)` cambia (06:00, salto de días, retroceso o zona horaria), pide los días con el patrón `_busy`/`_working`/`settled()` de la skill feature-flame. Mientras llegan, sigue con los anteriores.
    - Un fallo de los días se registra y no cambia lo que se ve.
    - `setOverrides(WorldOverrides)` y `setHemisphere(Hemisphere)` se aplican en el fotograma siguiente, sin fundido (D-11).
    - Tests con el reloj falso:
      - el día de clima cambia a las 06:00 (petición y `settled()`);
      - un salto del reloj sin fundido;
      - un retroceso a un día ya resuelto;
      - el forzado de clima y de estación, y quitarlo;
      - el cambio de hemisferio;
      - el fallo de los días.
    - `flutter test` y `flutter analyze` limpios.

  - Nota (T1 hecha):
    - `lib/game/world_time/world_time_controller.dart`: `WorldTimeController(setup, clock, getDisplayedWeatherDays, logger)` con `conditions`, `effects`, `hemisphere`, `overrides`, `setOverrides`, `setHemisphere` y `settled()`.
    - Las condiciones se calculan ya en el constructor, así que las capas tienen algo antes del primer fotograma.
    - Los días se piden cuando cambia el día de clima de la hora vista respecto del último pedido (no del recibido). Así:
      - antes de la creación de la partida (RF-41) se piden una sola vez;
      - un fallo se registra una sola vez y no se reintenta hasta el siguiente cambio de día.
    - 14 tests en test/game/world_time/world_time_controller_test.dart (cobertura del archivo, 42/42 líneas). Mutación comprobada: sin recalcular en `update`, fallan 9.

- [x] **T2. Controlador: pausa, fundido de vuelta y destellos.** RF-31, RF-38, RNF-2, RNF-5
  - Hecho cuando:
    - `pause()` detiene las condiciones, los efectos y los destellos.
    - `resume()` funde, en `light.returnFadeSeconds` (1 s real, con el `dt` del motor), de lo último que se mostró al estado de la hora vista actual. Si esa hora cae dentro de una transición, la muestra en ese punto.
    - Mientras el clima mostrado es tormenta, `FlashScheduler` (con el `Random` inyectado) avanza con `dt` y, mientras dura un destello, la luz es `boosted(boost)`.
    - Tests:
      - el fundido de vuelta a 0, 0,5 y 1 s;
      - la vuelta en mitad de una transición;
      - sin destellos en pausa ni fuera de la tormenta;
      - los destellos con semilla, nunca más de 3 por segundo (RNF-2).
    - `flutter test` y `flutter analyze` limpios.

  - Nota (T2 hecha):
    - API nueva del controlador:
      - `light`: la luz que dibujarán las capas (T3), con el fundido de vuelta y el destello;
      - `flashLit`, `paused`, `pause()` y `resume()`;
      - un parámetro `random` opcional para los destellos.
    - `conditions` sigue siendo la del modelo, sin destello ni fundido.
    - El fundido solo afecta a la luz: los efectos vuelven ya con el nivel de la hora vista.
    - Los destellos salen mientras hay algo de tormenta (`effects.flashes > 0`, también la forzada); si la tormenta se va, el destello encendido se apaga.
    - Sin `returnFadeSeconds` en los datos (valor por defecto 0), la vuelta es inmediata.
    - Tests con las reglas reales del disco (`test/support/real_world_time_rules.dart`): 13 tests nuevos, 27 en el archivo y cobertura de 72/72 líneas. Mutaciones comprobadas: sin el fundido o sin la pausa, fallan.

- [x] **T3. Capa de luz y velo de niebla.** RF-12, RF-15, RF-31, RF-33, RF-35, RF-37 · QUER-173, QUER-175
  - Hecho cuando:
    - `LightLayerComponent` dibuja un rectángulo del tamaño del viewport con `BlendMode.multiply` y color `rgb × intensidad`. Lee la luz del controlador, con el destello ya aplicado.
    - `FogEffectComponent` dibuja el velo (color y opacidad × el nivel de `EffectMix`) y dos bandas con degradado que se desplazan a `bandSpeedDp`.
    - Los dos se ajustan al cambiar el tamaño de la pantalla.
    - Tests:
      - color y modo de mezcla del `Paint` con valores de los datos, con tolerancia del 1 % (RF-35);
      - con nivel 0 la niebla no dibuja nada;
      - el desplazamiento de las bandas con `dt`.
    - `flutter test` y `flutter analyze` limpios.

  - Nota (T3 hecha):
    - `LightLayerComponent(light:)` y `FogEffectComponent(fog:, paused:)` reciben funciones que leen el controlador (por ejemplo, `light: () => controller.light`). Así se prueban sin montar el juego; T5 las conecta.
    - La capa de luz no dibuja nada si la luz es blanca e intensidad 1 (multiplicar por blanco no cambia nada).
    - Niebla:
      - el velo es un rectángulo con el color y la opacidad de `EffectMix`;
      - las bandas ocupan el 30 % del alto (al 15 % y al 55 %), con un degradado horizontal repetido que se desplaza a `bandSpeedDp`, la segunda en sentido contrario;
      - en pausa no se mueven.
    - Helper nuevo `test/support/recording_canvas.dart`: un `Canvas` que registra `drawRect` y `drawRawPoints` (este último para T4).
    - 12 tests nuevos (39 en test/game/world_time), con cobertura de 14/14 y 25/25 líneas.

- [x] **T4. Lluvia, tormenta y nieve.** RF-30, RF-31, RF-32, RF-34, RF-35, RF-36, RNF-5 · QUER-175
  - Hecho cuando:
    - `RainEffectComponent`:
      - tiene un conjunto fijo de gotas, creado con el `Random` inyectado y reciclado al salir por abajo;
      - dibuja con un solo `drawRawPoints(PointMode.lines)` por fotograma;
      - en lluvia o tormenta toma su densidad, velocidad, inclinación, opacidad y color de los datos, escalados por `EffectMix`.
    - `SnowEffectComponent` hace lo mismo con copos con vaivén (`swayDp`).
    - Soleado y nublado no dibujan nada (RF-34).
    - Tests:
      - número de gotas y copos visibles, velocidad, ángulo, opacidad y color según los datos, con tolerancia del 1 %;
      - una sola llamada de dibujo por fotograma;
      - con nivel 0 no se dibuja;
      - la misma semilla da las mismas posiciones.
    - `flutter test` y `flutter analyze` limpios.

  - Nota (T4 hecha):
    - `RainEffectComponent(drops:, capacity:, paused:, random:)` se instancia dos veces en T5: una para la lluvia y otra para la tormenta. Así, en el fundido de una a otra se ven las dos con su parte, cada una con un solo `drawRawPoints(PointMode.lines)`.
    - `SnowEffectComponent(flakes:, capacity:, paused:, random:)` dibuja los copos con `PointMode.points`.
    - `capacity` = la cantidad de los datos (el máximo); se dibujan las primeras `count` según el nivel de `EffectMix`.
    - Las gotas también nacen a la izquierda de la vista (−tan(ángulo) × alto), para que las inclinadas cubran el lado izquierdo. Al cambiar el tamaño de la vista, las posiciones se reescalan.
    - **Constantes de aspecto fijas en el código, sin datos (revisar en la revisión de arte de la 009c):**
      - la longitud de la gota es lo que cae en 1/60 s;
      - la línea de la gota mide 1 dp;
      - el copo mide 3 dp;
      - el vaivén es de 0,5 ciclos por segundo.

      Si arte quiere ajustarlas, pasan a `world_time.json` (cambio de esquema).
    - 23 tests nuevos (62 en test/game/world_time), con cobertura de 57/57 y 45/45 líneas. Mutación comprobada: un vaivén 3 veces mayor hace fallar el test.

- [x] **T5. Capas en los mapas de prueba.** RF-3, RF-12, RF-36, RF-38
  - Hecho cuando:
    - `addWorldTimeLayers(viewport, controller)` coloca las capas en el viewport con prioridades niebla −40, precipitación −30 y luz −20.
    - `MapSceneGame` recibe `worldTime`, `clock` y `effectsRandom` opcionales. Si hay setup:
      - en `onSceneLoaded` añade el controlador y las capas;
      - `lifecycleStateChange` llama a `pause()` y `resume()`;
      - expone `setOverrides`, `setHemisphere` y `setMeasureLight`.
    - `MapGame` y `ControlsGame` pasan los parámetros a `super`, y `ControlsGame` sigue llamando a `super.lifecycleStateChange`.
    - Tests (tests-flame):
      - las capas están en el viewport, con prioridad menor que el joystick y el botón de acción;
      - acompañan a la cámara al moverla;
      - sin setup no hay capas;
      - con el setup por defecto no hay efectos;
      - el segundo plano pausa y la vuelta funde.
    - `flutter test` y `flutter analyze` limpios.

  - Nota (T5 hecha):
    - `MapSceneGame` recibe un solo parámetro `worldTime: WorldTimeInputs?` (lib/game/world_time/world_time_inputs.dart) en lugar de varios sueltos. Lleva el setup, el `GameClock`, `GetDisplayedWeatherDays`, el logger y un `Random` opcional.
    - Tras `onSceneLoaded` añade el controlador al juego y las 5 capas al viewport, creadas con `worldTimeLayers(controller, random)`:
      - niebla −40;
      - lluvia, tormenta y nieve −30;
      - luz −20.
    - `worldTime` expone el controlador (null sin tiempo del mundo).
    - Métodos `setWorldOverrides` (no `setOverrides`, para no confundirlo con algo del juego) y `setHemisphere`; sin tiempo del mundo no hacen nada.
    - `lifecycleStateChange`: resumed → `resume()`; cualquier otro estado → `pause()`.
    - `MapGame` y `ControlsGame` pasan `super.worldTime`.
    - **`setMeasureLight` pasa a la 009c T4**, junto con `MeasureLight`: aquí todavía no existe ese tipo.
    - El controlador expone `rules`.
    - 12 tests nuevos (74 en test/game/world_time): capas en el viewport y bajo el joystick y el botón, que siguen a la cámara, pausa y vuelta en los dos juegos, forzado y hemisferio, setup por defecto sin dibujo y tormenta en el mapa grande.

- [x] **T6. [DEV] Las pantallas de prueba cargan el tiempo del mundo.** RF-12, RF-39, RF-43 · QUER-181
  - Hecho cuando:
    - `ControlsTestBloc` y `MapTestBloc` cargan `LoadWorldTimeSetup` junto a lo que ya cargan, y su estado listo lleva `worldTime`. No hay estados nuevos ni pantalla de error: el caso de uso nunca falla.
    - `ControlsGameView` y `MapTestPage` pasan `worldTime` y el `GameClock` al juego.
    - Los registros de las pantallas en core/di inyectan `LoadWorldTimeSetup`.
    - Tests:
      - bloc_test de los dos Bloc con el setup;
      - los tests de las pantallas siguen en verde.
    - Emulador (dev, horizontal): el mapa grande y el de 12 × 12 se ven con la luz de la hora actual.
  - Hecha (11 dic 2026; build_runner ejecutado con permiso del usuario). Cambios respecto al texto:
    - El estado listo lleva `WorldTimeInputs` (setup, reloj, días de clima y logger), no solo el setup: así el juego recibe todo junto. `WorldTimeInputs` pasa a Equatable.
    - Lo construye `WorldTimeInputsLoader` (lib/features/world_time/presentation), registrado en register_world_time e inyectado en los registros de las dos pantallas. Si el caso de uso devolviera un fallo, se registra y el mapa abre sin tiempo del mundo (RF-43).
    - Sin test de widget del paso a `MapGame`/`ControlsGame`: la vista solo pasa el valor; el juego con `worldTime` ya está probado en T5 y la vista se comprobó en el emulador.
  - Emulador Pixel_10, horizontal: a las 13:29 la luz es neutra; a las 00:57 los dos mapas se ven de noche y la interfaz de Flutter no se oscurece. Aviso: el texto de la interfaz de desarrollo (flecha de volver, «Lado del joystick») apenas se lee sobre el mapa de noche.
    - `flutter test` y `flutter analyze` limpios.
  - [DEV]: los estados son freezed. Tras cambiarlos, `dart run build_runner build --delete-conflicting-outputs`.

- [x] **T7. Las reglas nunca bloquean el arranque.** RF-43
  - Hecho cuando:
    - `registerSingletonAsync<WorldTimeRules>` (core/di/register_world_time.dart) captura cualquier error inesperado al cargar las reglas, lo registra con `logger.error` y usa `WorldTimeDefaults.rules`. `allReady` termina siempre.
    - Test: con un `LoadWorldTimeRules` que lanza, el contenedor queda listo y da las reglas por defecto, con el error en el log.
    - `flutter test` y `flutter analyze` limpios.
  - Hecha (11 dic 2026): la fábrica pasa a `loadWorldTimeRulesOrDefaults(loadRules, logger)` en register_world_time.dart; recibe el caso de uso de forma perezosa para capturar también un fallo al crearlo, y un `Left` (que hoy no ocurre) también da las reglas por defecto. El test usa un `GetIt` propio con la misma fábrica: en el contenedor real la fábrica arranca al registrarse y no se puede cambiar el caso de uso después. Comprobado por mutación (con `on FormatException` fallan los dos tests de errores).

## Revisión (11 dic 2026)
- Reviewer APROBADO en la 1.ª pasada. Arreglada la sugerencia 1: `_loadDays` captura también un error lanzado por el caso de uso y lo registra (antes se perdía en un futuro sin esperar). Quedan como opcionales para la 009c: dos degradados por fotograma en la niebla, lluvia y nieve que se actualizan con nivel 0, test débil «go with the camera» y el texto de la interfaz de desarrollo poco legible de noche.

## Pendiente de la 009a
- **Poda por la hora vista:** se deja como está (decisión del usuario, 11 dic 2026; RF-25 lo permite). Con el reloj de dev adelantado se borran los días resueltos, y al volver se recalculan.
- **`allReady` bloqueado:** decidido el 11 dic 2026, capturar el error (T7).
