# Tareas 004a — Controles y cámara: dominio
Estado: aprobado (3 dic 2026). Spec: specs/004a-controles-dominio/spec.md · Plan: specs/004a-controles-dominio/plan.md (y el maestro specs/004-controles-camara/plan.md) · Rama: feat/004a-controles-dominio (desde develop).

Orden de dependencia: T1 → T2 → … → T10 (T5 depende de T2; T6 a T10 de T1). Cada tarea: tests primero (en rojo), código, `flutter test` en verde, `flutter analyze` sin avisos, `dart format`, commit y parar. Las marcadas [DEV] requieren un comando que ejecutas tú (`flutter pub get`, `flutter gen-l10n`); en esta parte no hay ninguna. Los estados, eventos y entidades llevan freezed (`dart run build_runner build --delete-conflicting-outputs` lo ejecuto yo y los `.freezed.dart` se versionan). El dominio no importa Flutter ni `data`; `camera` no importa de `controls`. El tiempo es siempre el `dt` que se pasa a la función: ningún `DateTime.now()`. Los tests de mapas usan mapas de ejemplo en texto; no leen `assets/tiles/`. No se añade ninguna dependencia.

## Reglas y mapas escalonados

- [x] **T1. Reglas de controles y de cámara.** Crear `assets/data/controls_rules.json` (`joystickBaseDp` 112, `joystickThumbDp` 48, `joystickRestOpacity` 0,4, `restZoneDp` 128, `holdMilliseconds` 200, `tapSlopDp` 8, `runTiltThreshold` 0,5, `walkTilesPerSecond` 3, `runTilesPerSecond` 5, `pathCellTiles` 0,5, `stuckSeconds` 0,5, `dogMinTiles` 2, `dogMaxTiles` 3, `dogTilesPerSecond` 6, `dogRepathSeconds` 0,5) y `camera_rules.json` (`zoom` 1, `settleSeconds` 0,3, `centralZoneFraction` 0,5, `snapDp` 0,5, `followerWeight` 0,25) con sus esquemas, las entidades `ControlsRules` y `CameraRules` (freezed), sus fuentes `ControlsRulesSource` y `CameraRulesSource` (todas las incidencias por campo, como `MapRulesSource`), `DesignCollection.controlsRules` y `cameraRules` y `docs/design-data.md`. RF-9, RF-24, RNF-8
  - Hecho cuando: el test de CI valida los 11 archivos y falla con un campo inválido de cada archivo nuevo (`holdMilliseconds` 0, `followerWeight` 1,5 o un campo que sobra); las fuentes devuelven las reglas del JSON real y, con varios campos mal, todas las incidencias juntas; `ValidateDesignData` valida las 11 colecciones y el arranque sigue en verde.

- [x] **T2. Mapas escalonados: entidades y proyección.** En `features/map/domain`: `ScreenRect`, `MapBounds` y `WalkableArea` (esquinas A, B, C y D en tiles, la caja `MapBounds` que las contiene y los cuatro triángulos de las esquinas de la caja, ver §7.7 del plan maestro), `MapOrientation.staggered` y `staggerAxis` propio del dominio en `MapDocument`, `IsometricProjection` con origen explícito (`forStaggered`, origen en la esquina superior izquierda del archivo), `WorldMap` con `bounds`, `walkable` y `blockedZones` (colisiones del archivo más los triángulos), y `MapRules.cameraMarginTiles` (JSON 2, esquema y fixtures de los tests de `test/features/map`). RF-23, RF-26, RF-32, RF-35
  - Hecho cuando: los tests comprueban la ida y la vuelta de la proyección escalonada con varios puntos; que para un rectángulo de ejemplo A, B, C y D tocan cada uno un lado de la caja, que los cuatro triángulos más el cuadrilátero suman el área de la caja y que un punto del cuadrilátero no está en ningún triángulo; que un mapa isométrico conserva `bounds` = el mapa entero y no tiene triángulos (los tests del mapa de 12 × 12 siguen en verde); y que un `cameraMarginTiles` menor que medio ancho de tile es una incidencia de las reglas.

- [x] **T3. Movimiento con límites y zona transitable.** `CollisionResolver.move` recibe `MapBounds` en lugar de `width/height` y `MoveOnMap` pasa `map.bounds` y `map.blockedZones`. RF-23, RF-35
  - Hecho cuando: todos los tests de colisiones y de `MoveOnMap` de 003 pasan con los límites equivalentes; y los nuevos comprueban que en una zona transitable rotada un círculo se detiene en su borde inclinado y desliza por él en diagonal, que no sale por las puntas ni por las esquinas de la caja, y que con coordenadas negativas de `y` el movimiento es el mismo.

- [x] **T4. Parser y validador de mapas escalonados.** `MapDocumentParser` lee mapas escalonados (posiciones, rectángulos y polígonos en píxeles de pantalla del archivo, convertidos con la proyección; objeto con imagen anclado abajo a la izquierda en el escalonado, abajo al centro en el isométrico) y `limites/transitable`; `MapValidator` acepta isométricos y escalonados por filas (eje x y hexagonales, no) y con `requireWalkable` exige la capa `limites`, el rectángulo `transitable` a `cameraMarginTiles × tileHeight` o más de cada borde y `inicio` dentro; `LoadMap` recibe `requireWalkable` y construye el `WorldMap` con `bounds` y triángulos. RF-32, RF-39
  - Hecho cuando: con mapas de ejemplo en texto los tests comprueban objetos y colisiones convertidos a tiles, el anclaje, el punto `inicio`, un eje x y un hexagonal como incidencia de orientación, y `transitable` ausente, fuera del mapa o a menos del margen como incidencia con archivo, capa y motivo; `LoadMap` con y sin `requireWalkable` en mapas escalonados e isométricos; y `mapa_prueba.tmx` sigue validando igual.

## Cámara

- [x] **T5. Cámara: límites y seguimiento.** En `features/camera/domain`: `CameraView` y los servicios `CameraBounds` (la zona transitable más el margen, en píxeles) y `CameraFollow` (un paso: punto ponderado, suavizado, ajuste a la zona central y a los límites, ver §7.6 del plan maestro). RF-24, RF-25, RF-26, RF-27, RF-28, RF-29, RF-30
  - Hecho cuando: los tests comprueban que el punto que sigue la cámara es 75 % jugador y 25 % perro (con `followerWeight` cambiado, otro reparto) y que si solo se mueve el perro la cámara se mueve un 25 % de lo que él; el asentamiento (98 % en 0,3 s y centrada dentro de `snapDp` en menos de 1 s con pasos de 16 ms); la cámara en cada uno de los cuatro bordes y las cuatro esquinas sin que lo visible pase del límite; un límite menor que lo visible (centrado en ese eje); una simulación corriendo a 5 tiles/s con el perro a 3 tiles en la que ambas bases quedan dentro de la zona central siempre que la cámara no esté en un límite; vista inicial ya centrada; y que al cambiar el lienzo de 16:9 a 21:9 se conservan los límites.

## Controles

- [x] **T6. Clasificación del dedo.** En `features/controls/domain`: `TouchEvent` y `TouchClassifier` (§7.1 del plan maestro). RF-1, RF-3, RF-4, RF-5, RF-18, RF-40
  - Hecho cuando: los tests, que pasan `dt` y posiciones directamente, comprueban toque corto a 199 ms y 8 dp, joystick a 200 ms exactos y con 9 dp antes de 200 ms (centrado en el origen del dedo), un temblor de 8 dp o menos sin joystick, segundo dedo ignorado, soltar con joystick activo, fuera de zona (corto = toque, largo o arrastre = nada), cancelar el puntero que reinicia el estado y dos toques cortos seguidos.

- [x] **T7. Joystick y movimiento.** `JoystickSide`, `MovementState`, `JoystickReading`, `MoveCommand`, `JoystickModel` y `MovementMapper` (§7.2). RF-2, RF-3, RF-6, RF-7, RF-8, RF-9, RF-10, RF-12, RF-13, RF-14
  - Hecho cuando: los tests comprueban el recorrido máximo de 32 dp con la base de 112 y el mando de 48, inclinación 0, 49 %, 50 % y 100 % (parado, caminar, correr, correr), el mando sin salir de la base, la dirección en todas las direcciones de pantalla (no solo 8), que la velocidad en pantalla es la misma en todas las direcciones y distinta entre caminar y correr, que `MovementState` es un dato propio del resultado, el origen limitado para que la base entera quede en la zona segura, la posición de reposo y el hueco libre de la esquina contraria con el lado izquierdo y con el derecho, y que el lado por defecto es el izquierdo.

## Caminos

- [x] **T8. Rejilla y A\*.** `NavigationGrid` (celdas de `pathCellTiles` sobre `bounds`, libres según `blockedZones`) y `Pathfinder` (A* de 8 vecinos sin cortar esquinas y suavizado, §7.3). RF-15, RF-23, RNF-4
  - Hecho cuando: los tests con zonas de ejemplo comprueban camino recto, rodeando un obstáculo, por un paso estrecho, un hueco menor que el círculo (sin paso), origen igual al destino, sin camino, que el camino suavizado nunca cruza una zona ni sale de la zona transitable y que su longitud no supera en más de un 5 % la de la ruta óptima en rejilla; y un test de tiempo con la ruta más larga de una rejilla de unas 15.000 celdas termina por debajo de 50 ms en el equipo de desarrollo.

- [x] **T9. Destino de un toque y `FindPath`.** `DestinationResolver` y el caso de uso `FindPath` con `OutsideMapFailure` y `NoPathFailure` (§7.3). RF-15, RF-19, RF-20, RF-21, RF-22
  - Hecho cuando: los tests cubren punto libre y alcanzable (destino exacto), punto bloqueado (el punto libre más cercano), punto sobre un objeto (junto a su base y no donde se tocó), punto inalcanzable (la celda alcanzable más cercana, con el desempate por `y` y por `x`), punto fuera del mapa (`OutsideMapFailure`), ningún camino posible (`NoPathFailure`) y que la marca futura sería el destino resuelto y no el toque.

- [x] **T10. Seguir la ruta y perro de prueba.** `RouteFollower` y `FollowerPlanner` (§7.4 y §7.5). RF-16, RF-23, RF-34, RF-35
  - Hecho cuando: los tests comprueban avance por tramos, llegada que para, ruta vacía, que no se salta un waypoint con un `dt` grande; y para el perro, quieto entre 2 y 3 tiles, acercarse a más de 3, alejarse a menos de 2, que no atraviesa zonas ni sale de la zona transitable y que sin sitio a 2-3 tiles va al punto libre más cercano.

## Relación con Jira
| Subtarea | Tareas |
|---|---|
| QUER-156 Componente de joystick | T6, T7 (la lógica; el componente es de 004b) |
| QUER-157 Búsqueda de camino (A*) en rejilla isométrica | T8, T9, T10 |
| QUER-158 Tests del cálculo de camino | T8, T9 |
| QUER-159 Componente de cámara | T5 (la lógica; el componente es de 004b) |
| QUER-160 Límites por zona | T2, T3, T4, T5 |
| Transversales (reglas) | T1 |

## Tamaño
10 tareas (T2 y T4 son las más largas, hasta 30 min). Esta parte termina sin pantalla: se comprueba con tests y con los tests de CI. El juego y la pantalla son la spec 004b.
