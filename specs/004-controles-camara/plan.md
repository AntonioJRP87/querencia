# Plan 004 — Controles y cámara
Estado: aprobado (3 dic 2026). Spec: specs/004-controles-camara/spec.md (aprobada). Ramas: feat/004a-controles-dominio y feat/004b-controles-pantalla (004b tras mergear 004a). Sin código en esta fase.

## Alcance
Joystick flotante, «tocar para ir» con camino más corto, cámara que sigue al jugador, mapa grande de prueba de 48 × 36 tiles, jugador de prueba y perro de prueba, todo solo en el sabor dev. Cubre RF-1 a RF-42 y RNF-1 a RNF-8. Jira: QUER-35 (156, 157, 158) y QUER-36 (159, 160).

## Estado de partida
`develop` con la spec 003 integrada: `WorldMap`, `MapPoint`, `IsometricProjection`, `CollisionResolver`, `MoveOnMap`, `LoadMap`, `MapValidator`, `MapDocumentParser`, `MapGame` (suelo con `flame_tiled`, objetos con prioridad de profundidad, objeto de prueba), `depthPriority`, `MapTestPage` con su error, `register_map_test`, `FlavorExtensions.homeTestControls` y el test del grafo de `main_prod`. **Ninguna dependencia nueva.**

## Cambios aprobados fuera de 004 (el usuario los autorizó el 3 dic 2026)
1. **`core/`:** una ruta nueva (`core/router`) y un registro nuevo (`core/di`), como en 003b.
2. **Código de 003:** soporte de mapas escalonados y zona transitable (decisión 1), y `MapRules.cameraMarginTiles`. El mapa de 12 × 12 sigue siendo isométrico y no cambia de comportamiento.

# Plan técnico

## 1. Fuera del código Dart
| Qué | Detalle | RF |
|---|---|---|
| `assets/data/controls_rules.json` + esquema (nuevos) | `joystickBaseDp` 112, `joystickThumbDp` 48, `joystickRestOpacity` 0.4, `restZoneDp` 128, `holdMilliseconds` 200, `tapSlopDp` 8, `runTiltThreshold` 0.5, `walkTilesPerSecond` 1.6, `runTilesPerSecond` 3.5, `pathCellTiles` 0.5, `stuckSeconds` 0.5, `dogMinTiles` 2, `dogMaxTiles` 3, `dogTilesPerSecond` 4, `dogRepathSeconds` 0.5 | RF-1, 6, 7, 9, 14, 15, 34, RNF-8 |
| `assets/data/camera_rules.json` + esquema (nuevos) | `zoom` 1, `settleSeconds` 0.3, `centralZoneFraction` 0.5, `snapDp` 0.5, **`followerWeight` 0.25** (peso del perro en el punto que sigue la cámara; el del jugador es `1 − followerWeight`) | RF-24, 25, 27, 30, RNF-8 |
| `assets/data/map_rules.json` y su esquema | `cameraMarginTiles` 1 (margen lateral entre la zona transitable y el borde de la cámara, en altos de tile: 64 px) y `cameraMarginVerticalTiles` 1,5 (margen arriba y abajo: 96 px, la altura del jugador de prueba). Se comprueba que el margen es al menos medio ancho de tile (64 px) y que la zona transitable queda a margen + medio ancho de tile (lados) o + media fila (arriba y abajo) del borde del dibujo: el borde de un mapa escalonado es un zigzag y con 2 tiles de margen la cámara enseñaba el fondo (verificado en el emulador) | RF-26, 28, 32 |
| `DesignCollection` y su validación | Pasa de 9 a 11 archivos (`controlsRules`, `cameraRules`); `docs/design-data.md` actualizado | RNF-8 |
| `assets/tiles/mapa_grande.tmx` (nuevo; solo dev, la carpeta ya lo es) | **Escalonado** (`staggered`, eje y, 48 columnas × 36 filas), tile de archivo 256 × 128. Capas `suelo`, `objetos`, `colisiones`, `limites` (rectángulo `transitable`) y punto `inicio`. Arte provisional (suelo, árbol, casa, «maleza» para el borde) generado por script, no versionado | RF-31, 32 |
| Claves ARB (es, en, mismas claves) | `bigMapOpen` («Mapa grande» / «Big map»), `joystickSideLeft`, `joystickSideRight`, `joystickSideLabel`. Los errores reutilizan `errorMapTitle`, `errorMapBody` y `errorDesignDataItem`. Los objetos de prueba no llevan texto (principio 6) | RF-11, 31, 39, RNF-5 |
| Esquema de Drift | Sin cambios | — |

## 2. Dominio
### 2.1 `lib/features/map/domain` (cambios)
| Archivo | Cambio | RF |
|---|---|---|
| `entities/screen_rect.dart` (nuevo) | Rectángulo en píxeles lógicos | RF-26, 32 |
| `entities/map_bounds.dart` (nuevo) | Rectángulo en tiles `x0, y0, x1, y1` (para el movimiento) | RF-23, 35 |
| `entities/walkable_area.dart` (nuevo) | Zona transitable: un `ScreenRect` (lo que se ve) más lo derivado en tiles (esquinas y cuatro triángulos bloqueados, ver 7.7) | RF-23, 26, 32 |
| `entities/map_document.dart` | `MapOrientation` gana `staggered`; campo `staggerAxis` (propio del dominio) y `WalkableArea? walkable` | RF-32 |
| `entities/world_map.dart` | Campos `bounds` y `walkable`; `blockedZones` = colisiones del archivo más los triángulos del borde. En un mapa isométrico, `bounds` = el mapa entero y no hay triángulos (igual que hoy) | RF-23, 35 |
| `entities/map_rules.dart` | `cameraMarginTiles` | RF-26 |
| `services/isometric_projection.dart` | Constructor con origen explícito (`forStaggered`: origen en la esquina superior izquierda del archivo); el isométrico no cambia | RF-32 |
| `services/collision_resolver.dart` | `move` recibe `MapBounds` en lugar de `width/height` | RF-23, 35 |
| `usecases/move_on_map.dart` | Usa `map.bounds` y `map.blockedZones` | RF-23, 35 |
| `services/map_validator.dart` | Acepta mapas isométricos y escalonados por filas (los de eje x y los hexagonales, no); con `requireWalkable`: capa `limites`, rectángulo `transitable` obligatorio y a `cameraMarginTiles` o más del borde; `inicio` dentro de la zona transitable | RF-26, 32, 39 |
| `usecases/load_map.dart` | `LoadMapParams` gana `requireWalkable` | RF-39 |

### 2.2 `lib/features/controls/domain` (nuevo)
**Entidades (freezed)**: `ControlsRules`, `JoystickSide { left, right }`, `MovementState { idle, walking, running }` (RF-8), `JoystickReading { direction, tilt }`, `MoveCommand { direction, state, tilesPerSecond }`, `MapPath { waypoints, destination }`, `TouchEvent` (unión: `JoystickShown(origin)`, `JoystickMoved(offset)`, `JoystickReleased`, `ShortTap(position)`, `Ignored`).

**Servicios (puros, sin reloj ni Flutter)**
| Servicio | Responsabilidad | RF |
|---|---|---|
| `TouchClassifier` | Máquina de estados del dedo: toque corto, mantener, arrastrar, un solo dedo de suelo; los dedos que empiezan en el hueco del botón no cuentan | RF-1, 4, 5, 18, 40 |
| `JoystickModel` | Origen y dedo → desplazamiento limitado, inclinación 0–1, dirección | RF-2, 3, 6, 7, 8 |
| `MovementMapper` | Dirección en pantalla → movimiento en el mapa con velocidad uniforme en pantalla; estado por el umbral | RF-2, 6, 7, 8, 9 |
| `NavigationGrid` | Rejilla de celdas de `pathCellTiles` sobre `bounds`; una celda es libre si el círculo de la base no solapa ninguna zona de `blockedZones` (`CollisionResolver.overlaps`) | RF-15, 23 |
| `Pathfinder` | A* sobre la rejilla (8 vecinos, sin cortar esquinas) y suavizado | RF-15, 23, RNF-4 |
| `DestinationResolver` | Destino real de un toque: libre, bloqueado, sobre objeto, fuera | RF-15, 19, 20, 21, 22 |
| `RouteFollower` | Camino, posición y distancia → siguiente punto y llegada | RF-16, 23 |
| `FollowerPlanner` | Si el perro se mueve y hacia dónde para quedar a 2–3 tiles | RF-34, 35 |

**Casos de uso (`Either<Failure, T>`)**
| Caso de uso | Entrada → salida | Fallos | RF |
|---|---|---|---|
| `FindPath` | `(map, from, tapped, tappedObjectBase?)` → `MapPath` | `OutsideMapFailure` (RF-22), `NoPathFailure` (RF-21) | RF-15 a 23 |
| `MoveOnMap` (existe) | Jugador y perro | `InvalidPositionFailure` | RF-2, 15, 23, 35 |
| `LoadControlsSetup` | `LoadMap` (con `requireStart` y `requireWalkable`) más las reglas de controles y de cámara | `DesignDataFailure` con **todas** las incidencias | RF-31, 39 |

El **tiempo** no se lee en ningún sitio: el juego pasa el `dt` de cada fotograma y las pruebas pasan `dt` directamente. No hay `DateTime.now()` (principio 4).

### 2.3 `lib/features/camera/domain` (nuevo)
| Archivo | Responsabilidad | RF |
|---|---|---|
| `entities/camera_rules.dart` | Reglas de cámara (freezed) | RF-24, 30 |
| `entities/camera_view.dart` | Centro de la cámara y tamaño visible, en píxeles lógicos | RF-24 |
| `services/camera_bounds.dart` | Rectángulo de cámara: la zona transitable más el margen | RF-26, 28, 32 |
| `services/camera_follow.dart` | Un paso: punto ponderado, suavizado, ajuste a la zona central y a los límites | RF-24 a 30 |

## 3. Datos
| Archivo | Responsabilidad | RF |
|---|---|---|
| `controls/data/datasources/controls_rules_source.dart` | Lee y valida `controls_rules.json` (todas las incidencias por campo, como `MapRulesSource`) | RNF-8 |
| `camera/data/datasources/camera_rules_source.dart` | Ídem con `camera_rules.json` | RNF-8 |
| `controls/data/repositories/controls_repository_impl.dart` | `ControlsRepository(loadControlsRules, loadCameraRules)` con `guard` | RF-39 |
| `map/data/datasources/map_document_parser.dart` (cambio) | Lee mapas escalonados: posiciones de objetos en píxeles de pantalla del archivo (no en tiles), las convierte con la proyección; el objeto con imagen se coloca por la alineación de su tileset (`bottom` o sin indicar: el centro de la base, como en el isométrico; `bottomleft`: la esquina inferior izquierda; otra, incidencia); el documento guarda el rectángulo `limites/transitable` en píxeles del archivo y `LoadMap` lo convierte a píxeles de pantalla con `renderScale` | RF-32 |

## 4. Presentación — `lib/features/controls/presentation`
Un Bloc para la pantalla (nunca Cubit).
| Archivo | Responsabilidad | RF |
|---|---|---|
| `bloc/controls_test_event.dart` | `ControlsTestOpened(fileName)`, `JoystickSideChanged(side)` | RF-11, 31 |
| `bloc/controls_test_state.dart` | `ControlsTestLoading`, `ControlsTestReady(setup, side)`, `ControlsTestFailed(failure)` (freezed) | RF-11, 39 |
| `bloc/controls_test_bloc.dart` | Llama a `LoadControlsSetup`; si hay incidencias las **registra todas**; guarda el lado en memoria | RF-11, 39 |
| `pages/controls_test_page.dart`, `controls_test_route.dart` | Pinta el estado; reutiliza `MapErrorView`; la ruta crea el Bloc y abre `mapa_grande.tmx` | RF-11, 31, 39 |
| `widgets/joystick_side_switch.dart` | Interruptor provisional del lado, en la zona segura arriba a la derecha, de 48 × 48 dp como mínimo | RF-11, 14 |
| `widgets/touch_surface.dart` | `Listener` alrededor del juego que reenvía los eventos de puntero | RF-1 a 5 |

| Estado | Qué muestra |
|---|---|
| `ControlsTestLoading` | Indicador de carga y `mapTestLoading` |
| `ControlsTestReady` | El juego a pantalla completa, flecha de volver e interruptor del lado |
| `ControlsTestFailed` con incidencias | En dev, `errorMapTitle`, `errorMapBody` y una línea por incidencia |
| `ControlsTestFailed` de otro tipo | Pantalla genérica |

`ControlsTestOpened` carga y emite `Ready` o `Failed`; `JoystickSideChanged` emite `Ready` con el lado nuevo y un `BlocListener` se lo pasa al juego.

## 5. Juego — `lib/game/controls` (solo llama a casos de uso; no lee datos ni hora)
| Archivo | Responsabilidad |
|---|---|
| `controls_game.dart` | `FlameGame` del mapa grande. Recibe el `ControlsSetup`, `MoveOnMap` y `FindPath` por constructor. En cada fotograma pasa `dt` al clasificador y mueve jugador, perro y cámara. Reutiliza suelo, objetos y `depthPriority` de `lib/game/map` |
| `components/player_test_component.dart` | Cápsula provisional azul con franjas de aviso (RF-33, 36) |
| `components/dog_test_component.dart` | Provisional naranja, de otra forma y con otras franjas (RF-33, 36) |
| `components/joystick_component.dart` | Base de 112 dp y mando de 48 dp; reposo al 40 % de opacidad; en el visor, no se mueve con la cámara |
| `components/destination_marker.dart` | Marca en el suelo en el destino resuelto |
| `camera_view_adapter.dart` | Aplica `CameraView` al visor de Flame |

Además, `lib/game/map/map_game.dart` y su suelo aprenden a dibujar un mapa escalonado (mismo `TiledComponent`, con la proyección escalonada).

**Entrada.** `TouchSurface` (Flutter) llama a `game.pointerDown/Move/Up/Cancel`; no se usan `TapCallbacks`/`DragCallbacks` de Flame (decisión 3).

## 6. Navegación y DI (solo dev)
- `core/router/route_names.dart`: `RouteNames.controlsTest` y `RoutePaths.controlsTest` (`/controls-test`), fuera de `RouteNames.all`.
- `core/di/register_controls_test.dart` (nuevo): fuentes, repositorio, `FindPath` y `LoadControlsSetup` como singletons perezosos y `ControlsTestBloc` como factoría. Lo llama `registerDebugTools`, que añade la ruta y el botón `bigMapOpen`.
- `test/architecture/main_prod_graph_test.dart`: `lib/features/controls/`, `lib/features/camera/`, `lib/game/controls/` y `register_controls_test.dart` son solo dev (RF-38).
- Test de capas: `controls` y `camera` importan de `map` (dominio); `camera` no importa de `controls`.

## 7. Lógica no trivial

### 7.1 Clasificación del dedo (RF-1, 4, 5, 18, 40)
```
estado: libre | indeciso(id, origen, t, enZona) | joystick(id, origen) | ignorado(id)
interfaz: conjunto de dedos que empezaron en el hueco del botón de acción (no cuentan como dedo del suelo)

bajar(id, pos, enZona, enHueco):
  si enHueco: interfaz += id; Ignored                  // el hueco es interfaz, no suelo (RF-5, 40)
  si estado != libre: Ignored                          // un solo dedo de suelo (RF-5)
  estado = indeciso(id, pos, t=0, enZona)

avanzar(dt):
  si indeciso y enZona: t += dt; si t >= 200 ms: estado = joystick; JoystickShown(origen)

mover(id, pos):
  si id en interfaz: Ignored                          // no se vuelve ni ruta ni joystick al salir del hueco
  si indeciso y distancia(pos, origen) > 8 dp:
     si enZona: estado = joystick; JoystickShown(origen)   // arrastre antes de 200 ms
     sino:      estado = ignorado(id)                      // RF-4
  si joystick: JoystickMoved(pos - origen)

subir(id):
  si id en interfaz: interfaz -= id; Ignored
  si indeciso (t < 200 ms y distancia <= 8): ShortTap(origen)   // en cualquier zona
  si indeciso fuera de zona y no es corto:   Ignored
  si joystick: JoystickReleased
  estado = libre
```
Con exactamente 200 ms ya es «mantener»; con exactamente 8 dp sigue siendo un toque corto (arrastrar es más de 8 dp). El origen es donde bajó el dedo. Cancelar el puntero o pasar a segundo plano reinicia el estado.

### 7.2 Joystick y movimiento (RF-2, 3, 6 a 9, 12 a 14)
```
recorrido = (base − mando) / 2 = 32 dp
desplazamiento = limitar(dedo − origen, recorrido)
inclinación = |desplazamiento| / recorrido
estado = inclinación == 0 ? idle : inclinación < 0.5 ? walking : running
velocidad en pantalla = tilesPorSegundo(estado) × longitud del eje del tile (igual en toda dirección)
deltaMapa = aMapa(direcciónPantalla) × velocidad × dt
```
Velocidad **uniforme en pantalla** y solo según el estado (la spec solo distingue caminar y correr). `MovementState` es un dato propio, para que la energía lo lea más adelante sin tocar el joystick (RF-8). El origen se limita para que la base entera quede en la zona segura (RF-14). En reposo, el joystick está en el hueco de 128 × 128 dp de la esquina del lado elegido y el de la esquina contraria queda vacío (RF-12, RF-13).

### 7.3 Rejilla, A* y destino (RF-15 a 23)
```
NavigationGrid(map): celdas de 0.5 tiles sobre map.bounds; libre(celda) = no overlaps(centro, radio, blockedZones)

FindPath(map, desde, toque, objetoTocado?):
  si toque fuera del mapa:  Left(OutsideMapFailure)                 // RF-22
  alcanzables = rellenar desde la celda de `desde` (solo celdas libres)
  objetivo = objetoTocado?.base ?? toque                            // RF-20
  si objetoTocado == null y libre(toque) y celda(toque) en alcanzables: destino = toque    // RF-15
  sino:
       candidato = pushOut(objetivo, radio, blockedZones)           // punto libre más cercano
       si candidato libre y celda(candidato) en alcanzables: destino = candidato
       sino: destino = centro de la celda alcanzable más cercana a objetivo
             (empate: menor y, luego menor x)                       // RF-19, 20
  si no hay destino: Left(NoPathFailure)                            // RF-21
  camino = suavizar(A*(celda(desde), celda(destino)))               // RF-15
  Right(MapPath(waypoints, destino))
```
- **A\*:** heurística octil, coste 1 recto y 1,414 diagonal; una diagonal no se permite si alguna de las dos celdas vecinas no es libre.
- **Suavizado (cuerda tensa):** desde cada punto avanza al más lejano al que se llegue en línea recta comprobando con pasos de medio radio que el círculo no solapa ninguna zona (el mismo criterio que `CollisionResolver.move`); así no se pasa por huecos que el círculo no cabe. El último punto es el destino exacto.
- **Coste:** en el mapa grande la caja del rectángulo transitable en tiles mide unos 61 × 61 tiles, es decir, unas 15.000 celdas a 0,5 tiles, de las que unas 5.400 son transitables. Se construye una vez al abrir el mapa; A* y el relleno son del orden de milisegundos (RNF-4). Se mide con un test.
- **Toque sobre un objeto:** el juego busca qué objeto del mapa contiene el toque (por su imagen; el de más prioridad, el más cercano a la cámara) y pasa su base. La regla de «punto libre junto a él» es del dominio.

### 7.4 Seguir la ruta y cancelar (RF-16, 17, 18, 23, 41, 42)
```
cada fotograma con ruta:
  siguiente = RouteFollower.advance(camino, posición, walkTilesPerSecond × dt)
  pos' = await MoveOnMap(posición, siguiente)
  si pos' no avanza durante stuckSeconds: cancelar la ruta y registrar     // salvaguarda
  si llegó: parar y quitar la marca

nuevo ShortTap     : sustituye camino y marca                              // RF-17, 42
JoystickShown      : cancela la ruta y quita la marca                      // RF-18, 42
pulsar el botón    : no cancela ni sustituye ruta ni joystick               // RF-18 (no es gesto de movimiento)
sin camino (RF-21) : ni ruta ni marca; se registra el motivo
```
La marca se coloca en `MapPath.destination`, nunca en un toque imposible (RF-41).

### 7.5 Perro de prueba (RF-34, 35, 36)
```
d = distancia(perro, jugador)
si 2 <= d <= 3: no se mueve
si d > 3: ruta al jugador (FindPath cada dogRepathSeconds); avanza a dogTilesPerSecond hasta d <= 2.5
si d < 2: se aleja por la línea jugador→perro hasta d >= 2 (MoveOnMap; desliza si choca)
sin sitio libre a 2–3 tiles: al punto libre más cercano (pushOut)
```
`dogTilesPerSecond` (4) supera a correr (3,5) (valores del 9 dic 2026), para que siempre alcance al jugador. Sin ningún otro comportamiento.

### 7.6 Cámara (RF-24 a 30, 32)
```
límites = zona transitable (rectángulo en pantalla) ampliada margen × tileHeight por los cuatro lados
mitad = lienzo / (2 × zoom)

paso(vista, jugador, perro, dt):
  objetivo = (1 − peso) × base(jugador) + peso × base(perro)        // peso = followerWeight = 0.25
  τ = settleSeconds / 4                                              // 98 % en settleSeconds
  nueva = vista + (objetivo − vista) × (1 − exp(−dt / τ))
  si |objetivo − nueva| < snapDp: nueva = objetivo                   // termina de centrar (RF-25)
  nueva = ajustarAZonaCentral(nueva, jugador, perro)                 // RF-27
  nueva = ajustarALimites(nueva, límites, mitad)                     // RF-26, 28: manda sobre la zona central
  devolver nueva

ajustarALimites, por eje: si límites.ancho < 2 × mitad: centro del límite
                          sino: clamp(c, límites.izq + mitad, límites.der − mitad)
```
- **Punto ponderado (75 % jugador, 25 % perro):** la cámara apenas se mueve cuando solo se mueve el perro (un 25 % de lo que él se mueve). El peso es `followerWeight` en las reglas de cámara.
- **Zona central como restricción dura:** las bases de jugador y perro deben quedar a menos de `centralZoneFraction / 2` del ancho y del alto del lienzo del centro. Con el perro a 3 tiles en horizontal (unos 271 dp) y el peso de 0,25, el perro queda a unos 203 dp del centro, por encima de los 200 dp de la zona: ahí la restricción mueve la cámara unos píxeles. Por eso es una restricción y no una propiedad esperada.
- **Se detiene cuando el borde de lo visible llega al límite**, no su centro (RF-26): el límite se recorta con `mitad`.
- **Cámara en el límite (RF-28):** manda el límite y el jugador se acerca al borde de la pantalla. Para que siga **entero a la vista**, el margen vertical de 96 dp es la altura entera del jugador de prueba (96) y el lateral de 64 supera la mitad de su ancho (16).
- **Arranque (RF-29):** la vista empieza en el objetivo ya ajustado. **Redimensionar (RF-30):** `mitad` se recalcula con el lienzo y el zoom es fijo.

### 7.7 Mapa escalonado y zona transitable (RF-26, 28, 32, 23, 35)
Un mapa escalonado de Tiled es el mismo enlosado en rombos que el isométrico, pero recortado en un rectángulo en pantalla. La lógica se queda en el espacio isométrico en tiles (colisiones circulares, rejilla, profundidad `x + y`); solo cambia el origen de la proyección.
```
Mapa escalonado 48 × 36, tile lógico 128 × 64:  rectángulo de 6208 × 1184 px (flame_tiled: ancho = 48 × 128 + 64, alto = 37 × 32)
zona transitable = rectángulo en pantalla a ≥ 128 px del borde:  ≈ 5952 × 928 px (≈ 75 % del mapa)
esquinas en tiles: A = aMapa(izq, arriba), B = aMapa(der, arriba), C = aMapa(der, abajo), D = aMapa(izq, abajo)
bounds = caja de A, B, C, D en tiles;  (A, B, C, D tocan, una a una, los cuatro lados de la caja)
triángulos bloqueados = (esquina, B, A), (esquina, C, B), (esquina, D, C), (esquina, A, D), uno en cada esquina de la caja
```
`blockedZones` añade esos cuatro triángulos a las colisiones del archivo; así el movimiento, la rejilla y el perro respetan la zona transitable sin código nuevo en `CollisionResolver` (solo cambia su recorte a `bounds`).
```
validar(doc, reglas, requireWalkable):
  orientación escalonada por filas o isométrica; si no: incidencia orientation
  si requireWalkable: capa limites y rectángulo transitable obligatorios
  transitable a >= cameraMarginTiles × tileHeight de los cuatro lados del mapa, si no: incidencia
  inicio dentro de transitable
```
La cámara, para su parte, usa el rectángulo de pantalla tal cual (RF-26, 28).

## 8. Decisiones técnicas (con la alternativa descartada)
1. **El mapa grande, y todos los mapas de zona, son escalonados.** `flame_tiled` 3.1.2 los dibuja desde hace varias versiones (con pruebas de imágenes de referencia propias) y `tiled` 0.11.1 lee `staggeraxis` y `staggerindex`. Un escalonado es un rectángulo en pantalla: el rectángulo de cámara es el mapa menos un borde fino y la zona transitable queda en torno al 75 %. *Descartada:* mapa isométrico en rombo con una zona transitable de 20 × 14 tiles (16 %), porque la caja de la cámara sobresale del rombo; habría perjudicado a las zonas reales (granja, pradera, pueblo). *Consecuencia a vigilar:* un escalonado de 48 × 36 mide 6208 × 1184 px (casi 5 : 1); el mismo número de tiles que el rombo, pero muy alargado. Si diseño quiere otra forma, cambia las filas y columnas del archivo, no el código.
2. **La lógica sigue en el espacio isométrico en tiles** y el escalonado solo cambia el origen de la proyección. *Descartada:* una segunda lógica en píxeles de pantalla; duplicaría colisiones, rejilla y profundidad.
3. **Zona central como restricción dura sobre el suavizado**, con el punto que sigue la cámara ponderado (75 % jugador, 25 % perro). *Descartada:* seguir solo al jugador, que dejaría al perro fuera de la zona central a 3 tiles.
4. **Entrada con `Listener` y `TouchClassifier` propio.** Flame no tiene un umbral de 8 dp ni una pulsación de 200 ms. *Descartada:* `TapCallbacks` y `DragCallbacks` de Flame.
5. **Movimiento por fotograma con `MoveOnMap` (caso de uso asíncrono)**, un movimiento a la vez, como el arrastre de 003 (decisión 10 de 003b). El jugador se aplica con un fotograma de retraso; se acepta. *Descartada:* una regla de colisión síncrona desde el juego (saca una regla de los casos de uso).
6. **Velocidad uniforme en pantalla.** Descartada la uniforme en tiles: en isométrico sería el doble de rápida en horizontal.
7. **A\* en rejilla de 0,5 tiles + suavizado.** Descartado un grafo de visibilidad sobre los polígonos (más exacto, más código y más casos límite); la rejilla es lo que pide QUER-157.
8. **Zona transitable con triángulos bloqueados derivados**, no con un recorte nuevo en el resolutor. Descartado cambiar `CollisionResolver` para mover el círculo dentro de un cuadrilátero (más código en una pieza ya probada).
9. **Dos archivos de reglas (controles y cámara).** Descartado uno solo, que mezclaría dos dominios.
10. **Todo solo dev**, por `FlavorExtensions` y el test del grafo de `main_prod`.
11. **Un Bloc por pantalla** (`ControlsTestBloc`) que solo carga y guarda el lado; el gesto y el movimiento por fotograma no pasan por él (60 eventos por segundo serían ruido).
12. **Lado del joystick solo en memoria**: Ajustes y su guardado quedan fuera de alcance.

## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-1, 4, 5 | §7.1 `TouchClassifier`, §5 entrada |
| RF-2, 3 | §7.2, `JoystickModel`, `joystick_component` |
| RF-6, 7, 8, 9 | §7.2 `MovementMapper`, §1 `controls_rules.json` |
| RF-10 a 14 | §1 y §4 interruptor, §7.2 reposo y hueco, `joystick_component` |
| RF-15, 16, 19 a 23 | §7.3, §7.4, `FindPath`, `Pathfinder`, `DestinationResolver`, `RouteFollower`, §7.7 |
| RF-17, 18 | §7.1 y §7.4 |
| RF-24 a 30 | §7.6, `CameraFollow`, `camera_view_adapter` |
| RF-26, 28, 32 | §7.7, `CameraBounds`, validador, `mapa_grande.tmx` |
| RF-31 | §6 ruta y botón, `LoadControlsSetup` |
| RF-33, 36 | §5 componentes de los objetos de prueba, `depthPriority` |
| RF-34, 35 | §7.5 `FollowerPlanner`, §7.7 |
| RF-37 | `MapGame` de 003; el arrastre solo existe allí |
| RF-38 | §6 test del grafo de `main_prod` |
| RF-39 | §4 `ControlsTestBloc`, `MapErrorView`, `LoadControlsSetup` |
| RF-40 | §7.1 |
| RF-41, 42 | §7.4, `destination_marker` |
| RNF-1, 2, 3 | Manual en el emulador (profile) y tiempos de carga |
| RNF-4 | §7.3 coste; test de tiempo de `FindPath` |
| RNF-5, 6 | §1 ARB; test de widget al 150 %; zona segura |
| RNF-7 | §5 componentes sustituibles |
| RNF-8 | §1 JSON y esquemas |

## Estrategia de tests (mocktail y bloc_test; éxito, error y vacío)
Soporte nuevo: mapas de ejemplo en texto (isométricos y escalonados, con y sin `limites`, válidos y rotos), `FakeControlsRepository`, utilidades para simular punteros con `dt`.
| Qué | Tests | RF |
|---|---|---|
| `TouchClassifier` | 199 ms y 8 dp = toque corto; 200 ms o 9 dp = joystick; origen donde bajó el dedo; segundo dedo de suelo ignorado; un segundo dedo en el hueco no se ignora ni cuenta como dedo de suelo; apoyar, mantener, arrastrar o toque corto en el hueco no da ruta ni joystick (borde del hueco incluido); un dedo que sale del hueco no pasa a ruta ni joystick; cancelar reinicia; fuera de zona: corto = ruta, largo o arrastre = nada | RF-1, 4, 5, 40 |
| `JoystickModel`, `MovementMapper` | Recorrido máximo; inclinación 0, 49 %, 50 %, 100 %; estado y velocidad; velocidad uniforme; sin dirección = parado | RF-2, 3, 6 a 9 |
| `NavigationGrid`, `Pathfinder` | Recto, rodeando un obstáculo, paso estrecho, hueco menor que el círculo, sin camino, origen igual al destino; nunca cruza una zona; tiempo de la ruta más larga | RF-15, 21, 23, RNF-4 |
| `DestinationResolver`, `FindPath` | Punto libre, bloqueado, sobre objeto (junto a su base), inalcanzable, fuera del mapa | RF-15, 19 a 22 |
| `RouteFollower`, `FollowerPlanner` | Tramos, llegada, ruta vacía; rango 2–3, acercarse, alejarse, sin sitio | RF-16, 23, 34, 35 |
| `CameraFollow`, `CameraBounds` | Ponderación 75/25; el perro solo mueve la cámara un 25 %; asentamiento ≤ 1 s; cada borde y esquina sin pasar de los límites; ambas bases dentro de la zona central corriendo; límite menor que lo visible; arranque centrado | RF-24 a 30 |
| Mapas escalonados (dominio) | Proyección con origen explícito (ida y vuelta); `bounds` y triángulos de una zona de ejemplo; el círculo no sale de la zona transitable; el mapa isométrico de 12 × 12 no cambia | RF-23, 32, 35 |
| Parser y validador (ampliación) | Objetos y colisiones en píxeles de pantalla; anclaje abajo a la izquierda; eje x y hexagonal rechazados; `transitable` ausente, fuera o a menos del margen = incidencia; `inicio` fuera | RF-32, 39 |
| `CollisionResolver`, `MoveOnMap` (ampliación) | Recorte a `bounds`; todo lo anterior intacto | RF-23, 35 |
| `ControlsTestBloc` (bloc_test) | Cargando → listo; → fallo con incidencias registradas; cambio de lado | RF-11, 39 |
| Widget | Página en cada estado con el juego sustituido; interruptor al 150 % y es/en; `TouchSurface` reenvía los punteros | RF-11, 31, RNF-5 |
| Juego (`testWidgets` con `tester.runAsync`) | El suelo escalonado mide 6208 × 1184 y coincide con la proyección; toque corto → ruta y marca; mantener → joystick y se cancela la ruta; segunda ruta sustituye la marca; el perro sigue a 2–3 tiles; orden por profundidad | RF-1, 17, 18, 32, 33, 34, 36, 41, 42 |
| Archivo del mapa grande (CI) | `map_files_test` valida `mapa_grande.tmx`: 48 × 36, escalonado, `limites` a 2 tiles de altura del borde o más, `inicio` libre | RF-32 |
| Grafo de `main_prod` y contenedor | Prod no alcanza las piezas nuevas; dev las registra | RF-38 |
| Manual en el emulador, horizontal, dev | Criterios de finalización de la spec: las cuatro esquinas, 60 fps en profile, carga < 2 s, ambos lados del joystick, giro y segundo plano | RF-1 a 42, RNF-1 a 3 |

## Riesgos
- **Escalonado + proyección:** que las posiciones de Tiled coincidan con el suelo dibujado por `flame_tiled` (anclaje, índice par o impar). Se comprueba con un test (tamaño del suelo y una baldosa conocida) y viendo el mapa; si no coinciden, se ajusta el desplazamiento y no la spec. El usuario puede abrir `mapa_grande.tmx` en Tiled, como con el de prueba.
- **Forma muy alargada del mapa de prueba** (casi 5 : 1): vale para probar cámara y rutas; las zonas reales pedirán otras filas y columnas (decisión 1).
- **Rendimiento de A\*:** unas 15.000 celdas; a 2 repeticiones por segundo del perro es despreciable. Si el test de tiempo falla, se pasa a una caché o a un aislado.
- **Fotograma de retraso del movimiento asíncrono:** se mide en el emulador; si se nota, se pasa a la alternativa de la decisión 5.
- **Zona central frente a límites:** en un borde manda el límite (RF-28), como dice la spec.
- **`flame_tiled`:** líneas finas entre tiles en algunos dispositivos (como en 003b); se mira en el emulador.

## Previsión de tareas (dividido en 004a y 004b; tareas en sus carpetas)
- **004a — Controles y cámara en el dominio (specs/004a-controles-dominio, 10 tareas):** reglas y sus fuentes (`DesignCollection` a 11); mapas escalonados en el dominio (entidades y proyección); movimiento con `bounds` y triángulos; parser y validador escalonados y `LoadMap`; cámara (`CameraBounds`, `CameraFollow`); `TouchClassifier`; joystick y movimiento; rejilla y A*; destino y `FindPath`; `RouteFollower` y `FollowerPlanner`.
- **004b — Juego e interfaz (specs/004b-controles-pantalla, 8 tareas):** `mapa_grande.tmx` y su test de CI; suelo escalonado y componentes visuales; `ControlsGame` con entrada, jugador y ruta; perro y cámara en el juego; `LoadControlsSetup` y repositorio de reglas; Bloc, página, interruptor y ARB [DEV]; ruta, botón y registro solo dev; verificación manual y cierre [DEV].
