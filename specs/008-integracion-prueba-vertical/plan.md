# Plan 008 — Integración de la prueba vertical (perro, gallina y jugador de prueba)
Spec: specs/008-integracion-prueba-vertical/spec.md (aprobada 9 dic 2026) · Jira: QUER-152 (cierra QUER-33).
Skills: feature-flame, tests-flame. Constitución: principios 1-7 respetados (ver «Constitución» al final).

## 0. Orden y reparto
Cuatro bloques en orden de dependencia. Se propone dividir en dos specs hijas al hacer las tareas:
- **008a — datos y dominio** (A, B, C): velocidades, tooling del arte, dominio, carga de datos. Sin tocar Flame.
- **008b — juego, medición y cierre** (D, E, F): componentes, escena, contador, informe y aprobación.

## A. Velocidades y datos de diseño (RF-13, RF-14, RF-15)
| Archivo | Cambio |
|---|---|
| `assets/data/controls_rules.json` | `walkTilesPerSecond` 1.6, `runTilesPerSecond` 3.5, `dogTilesPerSecond` 4 (el esquema no cambia) |
| `docs/design-data.md` | fila de `controls_rules.json` con los valores nuevos |
| `specs/004-controles-camara/plan.md` (líneas ≈19 y ≈211) | valores nuevos (nota, sin reabrir tareas) |
| `test/features/controls/**` | los tests que fijan 3/5/6 pasan a leer `readControlsRules()` o a usar 1.6/3.5/4 (controls_rules_source_test, follower_planner_test, find_path_test, joystick_model_test, navigation_grid_test, touch_classifier_test, movement_mapper_test; revisar los de 005) |
| `assets/data/animal_art.json` + esquema (NUEVO, ver D1) | catálogo del arte |
| `assets/data/world_scenes.json` + esquema (NUEVO) | escena del mapa grande: `hens` (0-29), semilla, reglas de las gallinas |
| `tools/blender/models/border_collie/{layout,gait}.py`, `models/border-collie.json` | marcha: caminar para 1,6 y correr para 4 tiles/s (zancada = recorrido del apoyo / duración del apoyo; la comprobación `stride` ya lee controls_rules.json) |
| `.github/workflows/sprites-export-vertical.yml` | el filtro de rutas incluye `assets/data/controls_rules.json` (RF-13) |
| `tools/blender/models/hen/motion.py` | la velocidad implícita de caminar de la gallina se ajusta a la zancada (RF-12); el JSON de reglas fija `henWalkTilesPerSecond` |

**Re-exportación del perro (RF-14/15):** trámite aparte con sus 3 rondas de retoque (decisión del usuario). Se hace en 008a como tareas propias; el resto de la spec avanza con el arte actual y el script de sincronización (A2) lo sustituye al aprobarse.

**A2. Script de sincronización** `tool/sync_sprites.sh` (RF-1, RF-15, RF-21): con `gh run download` baja `<modelo>-output` de la última ejecución verde de `sprites-export-vertical` y copia atlas y JSON a `assets/sprites/<modelo>/`; escribe `assets/sprites/PROVENANCE.md` (ejecución, commit, versión de Blender, fecha). Se sube con una PR. No es Dart (principio 7).

**Pubspec:** `assets/sprites/` va solo en el sabor dev (como `assets/tiles/`, bloque `flavors`). Paso de CI en la compilación de prod (`ci.yml`, job build-android prod): falla si el APK/AAB contiene `assets/sprites/` (RF-21); comprobación con `unzip -l`. Requiere aprobación del usuario si toca un job existente (no es core/).

## B. Dominio (feature `animals`, nueva; RF-3, 4, 5, 10, 11, 12, 18, 19)
`lib/features/animal_art/{domain,data,presentation?}` y `lib/features/world_scene/domain`. Dart puro en domain.

Entidades (freezed salvo indicación):
- `SpriteSheetDefinition` (modelo, canvas, direcciones, atlas[name,file,w,h], animaciones[name, loop, frames por dirección con rect, pivot_canvas, offset]) — el formato «1» de la 006.
- `AnimalArt` (id `dog`/`hen`, alto en tiles, `SpriteSheetDefinition`, animaciones nominales: velocidad de cada una en tiles/s).
- `AnimalRules` (Equatable): `idleBelowTilesPerSecond` 0,1; `playbackMin` 0,8, `playbackMax` 1,2; `fps` 12; `directionHysteresisDegrees` 10; `shadowWidthRatio` 0,7, `shadowHeightRatio` 0,35, `shadowOpacity` 0,35; `cullMarginTiles` 1; `strideTolerance` 0,1 (todo en `animal_art.json`, RF-5, 7, 9, 10, 11).
- `HenWanderRules`: reposo 2-6 s, paseo ≤ 3 tiles, comer 1-3 s, probabilidades 50/30/20, recálculo ≥ 2 s, separación (RF-18, 19).
- `AnimalFacing` (enum 8 sectores s…se).

Servicios puros (sin Flame, sin reloj: el tiempo entra como `Duration dt`):
- `DirectionSelector`: `Bearing pick({previous, velocity})` — rumbo en pantalla desde el vector de movimiento real proyectado; sector de 45°; **histéresis**: cambia solo si el ángulo se aleja más de 22,5° + 10° del centro del sector actual; velocidad < umbral = conserva la última (RF-4).
- `AnimationSelector`: `AnimationChoice pick({speed, art})` — idle si < 0,1; punto medio entre caminar y correr nominales como frontera; la gallina no tiene correr (RF-10). Playback = clamp(real/nominal, 0,8, 1,2) (RF-11).
- `FrameClock`: `advance(dt)` acumula tiempo y da el índice (12 fps, bucle; pausa = no se llama) (RF-5, 6).
- ~~`StrideCheck`~~ (no se hizo en Dart: el JSON de la exportación no trae la zancada). RF-12 lo comprueba el CI de la herramienta (`stride_check` de `model_checks`, que lee `controls_rules.json`; el filtro de rutas relanza la exportación al cambiar las velocidades) y `PROVENANCE.md` anota las velocidades con las que se exportó cada arte (008a T10; revisado el 9 dic 2026).
- `HenBrain`: máquina de estados `rest → walk → eat` con `step(dt, view, occupied)` (un sorteo de caminar a menos de `recomputeSeconds` de la última elección de punto pasa a reposo; el juego debe limitar el paso al destino y abandonar un paseo sin progreso, como hace la ruta del jugador; `_tries` 8, `_nearestWalk` 0,5 y `_arrival` 0,05 están fijos en el código, pendiente de decidir si pasan a JSON); elección por probabilidades con `Random` inyectado (semilla de los datos); destino = punto libre visible a ≤ 3 tiles en línea recta, validado contra `WorldMap`/`NavigationGrid` (sin A*), no solapa a otro animal, ≤ 1 recálculo cada 2 s; `resetTimers()` tras volver de segundo plano (RF-6, 18).
- `ScenePlacement`: posiciones de aparición de N gallinas en celdas libres de la zona transitable, determinista por semilla; si no cabe, devuelve las que caben + aviso (RF-17, 19; casos límite).
- `AnimalDepth`: orden = regla de 003 (`depthPriority`) con desempate por x y luego id (RF-8).

Casos de uso (`Either<Failure, T>`): `LoadAnimalArt(AnimalArtParams)` en `animal_art/domain/usecases` → `AnimalArtSet` o `AnimalArtFailure` (falta atlas, falta JSON, formato ≠ «1», modelo no declarado en `animal_art.json`) con el nombre del modelo (RF-20, 22).
`LoadWorldScene` → hens, reglas, semilla (reutiliza `design_data`; fallos = error de configuración, RF-19).

## C. Datos (RF-1, 3, 20, 22, 23)
- `AnimalArtSource` (`rootBundle` por `AssetBundle` inyectado): lee `animal_art.json`, los JSON de cada modelo y valida que existan los atlas; devuelve bytes de PNG sin decodificar.
- `AnimalArtRepositoryImpl` → `AnimalArtRepository.load()`; errores inesperados → `AnimalArtFailure.unexpected` con logger.
- Decodificación a `ui.Image` **no** va en data ni en domain: la hace el cargador de lib/game (D2).
- `design_data`: el esquema de `animal_art.json` y `world_scenes.json` se añaden a `assets/data/schemas/`; el test de `design_data_files_test.dart` ya cubre «archivo sin esquema».

## D. lib/game (RF-2, 3, 5, 6, 7, 8, 9, 16, 17, 31)
| Archivo | Responsabilidad |
|---|---|
| `lib/game/art/atlas_loader.dart` | decodifica los PNG (`Flame.images`/`decodeImageFromList`), cuenta bytes (w×h×4) para la medición, `dispose()` los libera (RF-22, 23, 27) |
| `lib/game/art/animal_sprite_component.dart` | `PositionComponent` con la animación elegida: dibuja el rect del atlas con filtro bilineal, zoom 1, 1 px de sprite = 0,5 px lógicos, posición redondeada al píxel, pivote = pie; usa `DirectionSelector`/`AnimationSelector`/`FrameClock` del dominio (RF-2, 3, 5) |
| `lib/game/art/ground_shadow_component.dart` | elipse 70 % × 35 % del ancho del cuerpo, 35 % de opacidad, borde suave (`MaskFilter.blur`), bajo todos los actores (prioridad por debajo de `depthPriority`) (RF-7) |
| `lib/game/art/animal_actor.dart` | agrupa sprite + sombra; `cull(viewRect)` no pinta fuera de la vista con margen de 1 tile (la lógica sigue) (RF-9); `onLifecycle` pausa/reinicia (RF-6) |
| `lib/game/controls/components/dog_art_component.dart` / `player_art_component.dart` | sustituyen a `DogTestComponent`/`PlayerTestComponent` en dev; mismo contrato (posición, huella, id `dog`, «Acariciar») (RF-16, 31) |
| `lib/game/scene/hen_component.dart` | actor que ejecuta `HenBrain` con el `dt` del motor (RF-18) |
| `lib/game/controls/controls_game.dart` | se le inyecta `ArtBundle?` (nulo = componentes provisionales, tests antiguos intactos); crea perro, jugador y gallinas al terminar `onSceneLoaded`; pasa el `dt` al `HenBrain`; pausa por ciclo de vida (RF-6, 16, 17) |
| `lib/game/map/depth_priority.dart` | solo si el desempate por x/id exige tocarla; si no, `AnimalDepth` del dominio (RF-8) |
| `lib/game/measure/frame_probe.dart` | `addTimingsCallback` + `Stopwatch` de `core/time` inyectado; calienta 5 s, captura 20 s, 3 repeticiones; separa lógica (`update`) y dibujo (`render`) con medidores propios (RF-25) |

DI: `lib/core/di/register_animal_art.dart` (casos de uso, repositorio, fuente) y `register_world_scene.dart`; el pintado y la medición solo-dev se registran en `register_debug_tools`/`register_controls_test` (aprobado de antemano en core/di).

## E. Presentación, medición y escenas (RF-17, 22, 24, 25, 26, 27, 28, 29)
**Bloc `ControlsTestBloc` (existente):** se amplía con carga del arte: eventos `ControlsTestStarted` → estado `Loading` (con barra si > 2 s: se informa, no se falla), `Ready(setup, art, scene)`, `Failed(texto)` con el nombre del modelo (RF-20, 22); `SceneAnimalCountChanged(n)` solo dev (escenas 1/10/20/30) (RF-17, 25); `MeasurementToggled`. Nuevo `MeasurementBloc` (un Bloc por panel) con estados `Idle/Warming/Capturing/Done(report)`.
**UI (solo dev):** contador sobre el mapa con fps medio/p95, animales visibles y memoria de texturas (ARB con parámetros: `animalCounter(visible, total, fps, p95)`, `loadingArtSlow(seconds)`, `artLoadFailed(model)`) en `app_es.arb`/`app_en.arb` (RF-24).
**Escenas de medición:** el mismo mapa grande con 1, 10, 20 y 30 animales (perro + gallinas) todos en vista, jugador quieto en el centro, cámara fija (RF-25).
**Informe:** `docs/medicion-prueba-vertical.md` escrito a mano con lo leído en el emulador Pixel (memoria y fps p95 frente a ≤ 16,6 ms, solo informar; no certifica un móvil real, la medición en un móvil de gama media queda pendiente); memoria de texturas = Σ w×h×4 frente a 256 MB; memoria de proceso informada; tiempo de carga frente a 2 s; peso del paquete frente a 500 MB; opciones (sin aplicar) si algo falla; estimación del peor caso del GDD (30 animales + 8 vecinos + jugador + fauna) con el tamaño medido (RF-26-29). Ciclo abrir/cerrar ×3 ±10 % de memoria (RF-23).

## F. Jugador de prueba humanoide (RF-30, 31, 32)
`tools/blender/models/test_player/{layout,anatomy,rig,animations,build}.py` reutilizando `models/common` (parts, rig, posing, fur no), `models/test-player.json` (lienzo 1024, 2 tiles de alto, idle/walk/run, bucle, sin sombra), job `test-player` en `sprites-export-vertical.yml` con 60 min de timeout, comprobaciones genéricas de `vertical_checks` (sin umbrales anatómicos propios); la lámina conjunta incluye la barra de 2 tiles (RF-32). `PlayerArtComponent` lo usa en dev (RF-31).
RF-33: aprobación escrita del usuario como comentario en QUER-33 (Jira), tras las revisiones (máx. 3 rondas).

## Tabla RF → parte
RF-1 A2 · RF-2 D · RF-3 B, C, D · RF-4 B · RF-5 B, D · RF-6 B, D · RF-7 D · RF-8 B, D · RF-9 D · RF-10 B · RF-11 B · RF-12 A, B · RF-13 A · RF-14/15 A · RF-16 D · RF-17 B, D, E · RF-18 B, D · RF-19 A, B · RF-20 B, C, E · RF-21 A2 · RF-22 B, C, D, E · RF-23 D, E · RF-24 E · RF-25 D, E · RF-26 a 29 E · RF-30 F · RF-31 D, F · RF-32 F · RF-33 F.

## Decisiones (con alternativa descartada)
1. **Lógica de rumbo, animación y gallinas en dominio**, reproducción en lib/game. Descartado: lógica en el componente (viola «nada de lógica de negocio en Flame» y no se prueba sin motor).
2. **Catálogo `animal_art.json`** con ruta, altura y velocidad nominal por animación, no constantes en código (principio 2). Descartado: leer solo el JSON de la herramienta (no trae velocidades de juego).
3. **Gallinas sin A\***: línea recta a punto visible libre; si la línea choca, se descarta el punto y se reintenta (≤ 1 vez/2 s). Descartado: `FindPath` para 29 animales (coste de CPU en el móvil).
4. **`ControlsGame` recibe `ArtBundle?` opcional** y conserva los provisionales como respaldo. Descartado: reescribir los tests de 004/005 (no es lo pedido).
5. **Arte versionado en `assets/sprites/` solo dev**, no cargado por CI. Descartado: bajarlo en cada build (frágil, depende de 25 min de Blender).
6. **Medición con `addTimingsCallback` y modo profile**, informe a mano. Descartado: un `integration_test` automático (el móvil del usuario es el único árbitro, sin bloquear).
7. **Sombra como componente aparte** de baja prioridad y desenfoque simple. Descartado: sombra renderizada por Blender (QUER-383, coste y halo).
8. **Re-exportación del perro como trámite aparte** para no bloquear el resto (decisión del usuario).

## Estrategia de tests (skill tests-flame)
- Dominio (Dart puro): `direction_selector_test` (8 sectores, histéresis 10°, parado conserva, giros de 180°), `animation_selector_test` (umbral 0,1, punto medio, sin correr de gallina, clamp 0,8-1,2), `frame_clock_test` (12 fps, bucle, pausa), `hen_brain_test` (estados, probabilidades con `Random` fijo, ≤ 3 tiles, recálculo 2 s, sin solape, reinicio de temporizadores), `scene_placement_test` (celdas libres, sin sitio), `animal_depth_test` (desempate).
- Datos: `AnimalArtSource` con `FakeAssetBundle` (JSON bueno, ausente, formato «2», falta atlas, modelo no declarado); `readAnimalArt()` lee los assets reales: zancada ±10 % (RF-12) y existencia de los atlas.
- Casos de uso: `LoadAnimalArt` con repositorio `Mock` (mocktail), cada `Failure`.
- Bloc: `bloc_test` para `ControlsTestBloc` ampliado y `MeasurementBloc` (estados, error con nombre del modelo, carga lenta informada).
- Flame: `ControlsGameHarness` con arte falso pequeño (generado en memoria); comprobar dirección y animación tras mover al jugador, sombra bajo el actor, no se pinta fuera de vista pero la lógica sigue, pausa y reinicio, 30 animales sin solape.
- CI: test `yaml` del filtro de rutas con `controls_rules.json`; paso de prod sin `assets/sprites`; pytest del jugador de prueba y su manifiesto.
- Medición y aprobación: manual (emulador Pixel horizontal), registradas en el informe.
- Cobertura: dominio ≥ 80 %, global ≥ 60 %; Python 100 % como hasta ahora.

## Constitución
Principio 3 (dominio sin Flame, casos de uso con Either), 4 (reloj inyectado: `dt` del motor y Stopwatch de `core/time`; nada de DateTime.now), 5 (todo local), 6 (ARB es/en con parámetros), 7 (tools/ fuera del stack de la app). Dependencias nuevas: ninguna. Cambios en core/: solo registros en `core/di` y uso de `AppLogger` (aprobados); cualquier otro se pregunta. Esquema de Drift: sin cambios. Reglas del GDD: solo §6 (ya aprobado).

## Riesgos
Los de la spec (dirección inicial, sombra 35 %, gallina 0,29 tiles/s, móvil antiguo, peso del APK, patinaje del perro 4 vs 3,5, CI del humanoide sin medir). Añadido: 29 gallinas con `HenBrain` por fotograma — se mide con el contador antes de optimizar.
