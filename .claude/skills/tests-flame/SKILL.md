---
name: tests-flame
description: Úsala al escribir o revisar tests de lib/game y de la lógica de dominio que alimenta a Flame (búsqueda de caminos, entrada táctil, componentes, juegos), con mocktail, bloc_test y reloj inyectado. Modelo - la spec 004.
---
# Tests de una feature Flame

Espejo de `lib/`: `test/features/<f>/{domain,data,presentation}`, `test/game/<área>/...`. Un test en rojo
falla por UNA causa. Cobertura mínima: 80 % en domain, 60 % global (`flutter test --coverage`).

## 1. Dominio (la mayor parte de los tests)
- Son tests de Dart puro (`flutter_test`), sin Flame ni bundles. Ej.: `pathfinder_test.dart`,
  `touch_classifier_test.dart`, `joystick_model_test.dart`, `route_follower_test.dart`.
- Construye el escenario mínimo a mano: reglas `const ControlsRules(...)`, una sala pequeña
  (`NavigationGrid(bounds:, cellSize:, radius:, shapes:)`), un helper `rectangle(x1, y1, x2, y2)`.
- Camino: comprueba que existe, que rodea el muro (longitud <= una cota), que no atraviesa formas, y los
  límites (destino fuera, bloqueado, paso de exactamente 1 tile, NaN -> `InvalidPositionFailure`).
- Casos de uso: `await FindPath(rules)(params)` y asertar con `Either`
  (`result.getLeft().toNullable()`, `isLeft()`), cubriendo cada `Failure`.
- El tiempo entra como parámetro (`Duration`, `tick(time)`): se prueba con duraciones fijas, nunca con espera real.

## 2. Datos
- `*RulesSource`: `FakeAssetBundle({path: json})` (test/support) para JSON bueno, ausente, mal formado,
  valores erróneos y contradictorios (todos los problemas juntos).
- Reglas reales: `readControlsRules()` / `readCameraRules()` (`test/support/controls_files_check.dart`) leen
  `assets/data` del disco, así un cambio del JSON rompe el test.
- Repositorio con fuente que explota (`_ExplodingControlsSource`) para el error inesperado.

## 3. Componentes y juegos Flame
- Componente aislado: se instancia con su modelo y se llama a sus métodos (`show`, `move`, `release`, `layout`),
  asertando posición, tamaño y opacidad (ej. `floating_joystick_component_test.dart`). No hace falta cargar el juego.
- Juego completo: `testWidgets` + `ControlsGameHarness` (`test/support/controls_game_harness.dart`):
  - `harness.pump(tester, ...)` fija `tester.view` (800 x 360, DPR 1), monta `GameWidget`, espera
    `game.toBeLoaded()` dentro de `tester.runAsync` (assets e I/O reales) y hace `pump`.
  - Dedos: `game.pointerDown/Move/Up(id, Vector2)` directamente (sin gestos de Flutter).
  - Tiempo: NO se usa reloj real. `harness.advance(tester, game, ms, step: 10)` llama a `game.update(dt)` en
    pasos y espera `game.settled()` tras cada uno; `walkRoute` avanza hasta acabar la ruta.
  - Los pasos pequeños (10 ms) evitan que un salto grande atraviese un muro y esconda un bug.
- Aislar el juego de un caso de uso: pasa un doble por constructor (`moveOnMap: const _FrozenMoveOnMap()`,
  una subclase que devuelve `right(params.from)`) para ver qué hace el juego sin progreso (abandona la ruta
  tras `stuckSeconds`, con `logger.error` comprobado en `FakeAppLogger`).
- Cubre: toque corto vs mantener (190 ms / 200 ms), joystick cancela la ruta, un toque nuevo reemplaza la
  ruta, segundo dedo ignorado, dedos antes de cargar, segundo plano (`lifecycleStateChange`), cámara sin
  enseñar fuera del mapa en las esquinas, y mapa escalonado y no escalonado.

## 4. Reloj inyectado
- Código de dominio con hora de juego recibe `GameClock` (`lib/core/time`). En tests, `FakeGameClock`
  (`test/support/fake_game_clock.dart`): `clock.set(DateTime(...))` o `clock.advance(Duration(...))`.
  `FakeTicker` para lo que se dispara con ticks.
- Flame no lee reloj: su tiempo es `dt`, que el test fabrica. Prohibido `DateTime.now()` fuera de `core/time`,
  también en tests de lógica; los tests de lógica temporal usan el reloj falso.
- Herramientas de desarrollo (aceleración de tiempo, ausencias): probarlas también a velocidad alta (x1440).

## 5. Bloc y widgets de pantalla
- `bloc_test` + `mocktail`: `class _MockLoadControlsSetup extends Mock implements LoadControlsSetup {}`;
  `when(() => loadSetup(any())).thenAnswer((_) async => right(setup))`; `blocTest(... expect: [Loading, Ready])`.
  Dobles reutilizables en `test/support/mock_*.dart`. `registerFallbackValue` para tipos de parámetros propios.
- Solo Bloc (nunca Cubit). Los Bloc de un `testWidgets` se crean DENTRO del test; un Bloc emite siempre el
  primer estado.
- Widgets que alojan Flame (`ControlsGameView`): inyecta `createGame` para dar un juego con el bundle de test.
- Tests que arrancan la app: `mockPlatformChannel(tester)` y `tester.runAsync` si usan assets; con la pantalla de
  carga `pump`, no `pumpAndSettle`. Fallo de base de datos: `drop table`.

## Checklist
- [ ] Tests primero y en rojo por una sola causa; después el código.
- [ ] Dominio cubierto con casos límite (vacío, fuera de rango, NaN, borde exacto).
- [ ] Ningún `DateTime.now()`, ningún `Future.delayed` real para esperar tiempo de juego.
- [ ] Reglas reales leídas del disco al menos en un test de juego.
- [ ] `flutter analyze` sin avisos, `dart format .` y `flutter test --coverage` por encima de los mínimos.
