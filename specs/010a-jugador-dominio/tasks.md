# Tareas 010a — Jugador por capas: catálogo, dominio y datos
Estado: borrador (12 dic 2026)

Hija de specs/jugador/: la spec y el plan maestros se aprobaron el 12 dic 2026. Los RF, RNF y decisiones (D-n) son los de la maestra y no se copian aquí, para que no se desincronicen.

**Qué cubre del plan:**
- apartados 2.1 (dominio), 2.2 (datos) y 2.5 (DI);
- del 2.6, el catálogo y su esquema;
- apartado 5: orden de capas, rampa, máquina de animaciones y petición por el caso de uso;
- apartado 6: duraciones y nombres aprobados;
- del apartado 10, los tests de dominio y de datos.

**Rama:** feat/010a-jugador-dominio (desde develop).

**Jira:** QUER-45 pasa a En curso al empezar. Esta parte es sobre todo de QUER-184 (composición de capas).

**Límites:**
- No toca lib/game, la presentación, los ARB, tools/blender ni el arte: eso es de la 010b, la 010c y la 010d.
- Aprobado con el plan: `core/di/register_player.dart` y su orden en el contenedor. Cualquier otro cambio en core/ se pregunta antes.
- Sin dependencias nuevas.

**Nota para la 010c.** El índice real del arte (`assets/player/player_art_index.json`) no existe hasta el piloto de la 010b, y no está completo hasta la 010d. En la 010a el índice solo se prueba con datos falsos. Con un índice incompleto, la validación de RF-3 da el catálogo por inválido: la 010c debe decidir cómo arranca el mapa con el arte del piloto antes de cablear la carga.

- [x] **T1. [DEV] Velocidad de «caminar sin energía».** RF-4
  - Hecho cuando:
    - `ControlsRules` tiene `walkTiredTilesPerSecond`;
    - `controls_rules.json` lo lleva con 0,96, y el esquema y `docs/design-data.md` lo describen;
    - la fuente lo valida (mayor que 0 y como mucho caminar), con tests del valor ausente, de 0, negativo y mayor que caminar;
    - el test de las reglas reales leídas del disco comprueba 0,96 = 0,6 × 1,6;
    - `flutter test` y `flutter analyze` salen limpios.
  - [DEV]: `dart run build_runner build --delete-conflicting-outputs` (freezed).
  - Nota (T1 hecha, 12 dic 2026): el campo es obligatorio, sin valor por defecto en el código; los 10 tests que crean `ControlsRules` a mano llevan 0,96. Igual que caminar se acepta; más rápido, no. 2899 tests en verde.

- [x] **T2. Entidades del catálogo y del aspecto.** RF-1, RF-2, RF-5
  - Nota (T2 hecha, 12 dic 2026): en `lib/features/player/domain/entities`. El catálogo lleva `fps` (12) además de las listas; siluetas, peinados, conjuntos y herramientas son listas de ids, y los tonos y colores, `ColorRamp`. `PlayerCatalogFailure` reutiliza `DesignDataIssue` (archivo, campo, motivo). `PlayerArtIndex` usa `AnimalFacing` de animal_art para las direcciones. `PlayerLook.copyWith` a mano (sin freezed). 18 tests.
  - Hecho cuando existen, con Equatable y sin freezed:
    - `PlayerAnimation`: las 18 animaciones con su nombre en los datos y `fromWire`;
    - `PlayerCatalog` y `PlayerAnimationSpec`: segundos, bucle, herramientas y `frames` a 12 fps;
    - `ColorRamp` y `Rgb`;
    - `PlayerLook`;
    - `LayerKind` y `PlayerLayer`, con el nombre de modelo formado en un solo sitio (`player-body-s1`, `player-features-s1`, `player-outfit-<id>-s1`, `player-hair-<id>-s1`, `player-tool-<id>`);
    - `PlayerArtIndex`;
    - los failures del plan (`PlayerCatalogFailure` con incidencias de archivo, campo y motivo, `EmptyPlayerCatalogFailure`, `PlayerArtFailure(layer, cause)`, `NoPlayerFailure`).

    Hay tests de la igualdad, de `fromWire` (también un nombre desconocido), de los fotogramas (1,17 s → 14) y de los nombres de modelo de las 5 capas.

- [x] **T3. Datos de diseño: `player_catalog.json` y su esquema.** RF-1, RF-2
  - Nota (T3 hecha, 12 dic 2026): los segundos van con 2 decimales (0,67, 1,33, 1,17, 0,83), así que segundos × 12 no es entero exacto: la T4 debe comprobarlo con una tolerancia de 0,06 fotogramas (el redondeo a 2 decimales). Rampas provisionales de 4 colores. El esquema solo comprueba tipos: recuentos, colores y duraciones los valida la fuente (T4). `assets/data/` ya entra en los dos sabores. No es una colección comprobada al arrancar (igual que world_time).
  - Hecho cuando:
    - `assets/data/player_catalog.json` tiene los ids y las duraciones aprobados en el plan (apartado 6), el aspecto por defecto (s1, workwear, short, tone-3, brown) y rampas provisionales de 3 a 5 colores, que se ajustan en la revisión de arte;
    - `assets/data/schemas/player_catalog.schema.json` lo describe;
    - un test (`test/design_data/player_catalog_data_test.dart`) valida el archivo real contra el esquema;
    - `docs/design-data.md` nombra el archivo;
    - el catálogo va en los dos sabores (pubspec).

- [x] **T4. `PlayerCatalogSource`: validación completa (RF-3).** RF-2, RF-3
  - Nota (T4 hecha, 12 dic 2026): formato del índice fijado aquí: `{"fps": 12, "models": {"<modelo>": {"<animación>": {"<dirección>": <fotogramas>}}}}`; los modelos o clips de más no son error. El índice solo se comprueba si el catálogo no tiene problemas propios. «Vacío» = ninguna lista de opciones ni de animaciones con algo. Segundos × fps con tolerancia de 0,06 fotogramas; 0,6 y 1,2 s exactos están dentro del rango pero no son fotogramas enteros a 12 fps. Una animación «falta» solo si ningún elemento se llama así. `RulesFields` gana `boolean` y `peek` (con tests). 33 tests de la fuente.
  - Hecho cuando hay tests con `FakeAssetBundle` para:
    - un catálogo e índice válidos;
    - cada archivo ausente, ilegible o que no es JSON;
    - un catálogo vacío;
    - ids repetidos;
    - recuentos distintos de los del GDD, y faltan o sobran animaciones;
    - una rampa de 2 o de 6 colores, o con un color inválido;
    - una herramienta citada que no existe;
    - un aspecto por defecto inexistente;
    - una animación de una vez fuera de 0,6–1,2 s;
    - segundos × 12 que no es entero;
    - en el índice: falta un modelo, falta una animación o dirección, o el número de fotogramas no cuadra con la duración, para las capas completas y para las herramientas;
    - todos los problemas juntos en un solo informe.

    Cada incidencia nombra archivo, campo y motivo. Un test lee el catálogo real y no da ninguna incidencia de catálogo.

- [x] **T5. `SpriteFrame` con profundidad y fotogramas vacíos.** RF-13, RF-22
  - Nota (T5 hecha, 12 dic 2026): en el JSON, `depth` va en el fotograma (junto a `name`, en tiles) y el vacío es `"body": {"empty": true}`, como la sombra vacía de la 006; la 010b debe exportarlo así. `SpriteFrame.empty` tiene atlas `''` y rectángulo 0: los animales nunca lo tienen, y el jugador (010c) no lo dibuja. 5 tests nuevos; los de la 008 siguen en verde.
  - Hecho cuando:
    - `SpriteFrame` (animal_art) acepta `depth` (opcional, en tiles) y `empty`;
    - `sprite_sheet_parser` lee los dos;
    - hay tests de un fotograma con profundidad, de uno vacío, de una profundidad no numérica (que es un error del modelo) y de los JSON reales del perro, la gallina y el jugador de prueba, que se leen igual que antes;
    - los tests de la 008 siguen en verde.

- [x] **T6. Capas de un clip, rampa de cada capa y `RampSampler`.** RF-5, RF-13, RF-14, RNF-5
  - Nota (T6 hecha, 12 dic 2026): `PlayerLayers.layersFor` devuelve `Either<InvalidToolFailure, List<PlayerLayer>>` en orden fijo (cuerpo, rasgos, ropa, pelo, herramienta); `InvalidToolFailure` es nuevo en player_failures. `RampSampler.colorAt` devuelve un registro `(r, g, b)` de doubles 0-255 sin redondear. Vector de 144 casos (rampas de 3, 4 y 5 colores, extremos y fuera de rango) generado con un script de Python no versionado (scratchpad/t6/ramp_vector.py, semilla 1010); la 010b debe comprobar su `ramp.py` contra el mismo `test/fixtures/player/ramp_vector.json`. 13 tests.
  - Hecho cuando:
    - `layersFor` pasa los tests de las 18 animaciones: con y sin herramienta, cavar con azadón por defecto y con pala, una herramienta que la animación no usa (error) y las dos siluetas;
    - `TintResolver.rampFor` da la rampa de piel al cuerpo, la de pelo al pelo y `null` a rasgos, ropa y herramienta, con un test por capa (RNF-5);
    - `RampSampler.colorAt` pasa los extremos 0 y 1, los puntos medios de rampas de 3, 4 y 5 colores y una luminancia fuera de [0, 1] (que se recorta);
    - el vector `test/fixtures/player/ramp_vector.json` coincide en Dart con una tolerancia de 1e-9. Lo genera un script de Python aparte, no versionado, como el vector del clima; la 010b lo reutiliza.

- [x] **T7. `LayerOrder`, `BakeLayout` y `ResidentClips`.** RF-13, RF-17, RF-21, RNF-1
  - Nota (T7 hecha, 12 dic 2026): `BakeLayout(maxSize, margin)` recibe el tamaño del atlas y el margen como parámetros (los dará la 010c); empaqueta en filas en el orden del clip y devuelve `Either<ClipTooBigFailure, BakedClipLayout>`; `destinationOf(frame, capa)` da dónde se dibuja cada capa. El pivote del fotograma horneado sale de la primera capa no vacía (todas comparten el del lienzo; lo comprueba el CI). Un fotograma con todas las capas vacías es un fotograma horneado vacío. `ResidentClips.clips` devuelve pares (animación, dirección). 15 tests.
  - Hecho cuando:
    - `LayerOrder.orderFor` pasa los tests de cuerpo primero, del más lejano al más cercano, empates por el rango fijo, capas vacías fuera, sin cuerpo y sin profundidad;
    - `BakeLayout` calcula la caja unión de cada fotograma en el lienzo común y un empaquetado en estantes sin solapes que respeta el margen. Hay tests con fotogramas vacíos y con un clip que no cabe en 2048 (error), y el pivote de cada fotograma horneado coincide con el del lienzo;
    - `ResidentClips` da reposo, caminar y correr en 8 direcciones (24 clips) y cambia caminar por caminar sin energía con el interruptor;
    - un clip por demanda no es residente.

- [x] **T8. `PlayerAnimationState`.** RF-16, RF-18, RF-19, RF-26
  - Nota (T8 hecha, 12 dic 2026): la elección reposo/caminar/correr NO está aquí: el juego la sigue haciendo con el `AnimationSelector` de la 008 y la pasa como `PlayerMovement(animation, playback, facing)`; el estado solo cambia caminar por caminar sin energía. API: `request(animación, facing?)` → ticket; `markReady`/`markFailed(ticket)`; `advance(dt, movement:, tired:)`; `pause`/`resume`; `takeEvents()` → `AnimationStarted`/`AnimationFinished(reason: completed|interrupted|failed)`. Una pedida en bucle (dormir, o reposo/caminar desde el visor) sigue hasta moverse. El aspecto no forma parte del estado: cambiarlo no toca el fotograma. 18 tests (pasos de 83 334 µs: 1/12 s no es un número entero de µs).
  - Hecho cuando hay tests con `dt` fijos de:
    - movimiento como en la 008, con caminar sin energía si el interruptor está activo;
    - una animación de una vez que no empieza hasta marcarla como lista, avanza, termina (`completed`) y vuelve a reposo en la misma dirección;
    - el movimiento que la interrumpe (`interrupted`), sin herramienta después;
    - una animación nueva a mitad de otra, que empieza en el fotograma 0;
    - dormir en bucle hasta que se mueve;
    - la pausa y la vuelta;
    - un cambio de aspecto a mitad, que conserva el fotograma;
    - un salto grande de `dt` (× 1440), que termina una sola vez sin fotogramas fuera de rango.

- [x] **T9. Repositorio, `PlayerArtSource` y casos de uso de carga.** RF-2, RF-3, RF-21, RF-22
  - Hecho cuando:
    - `PlayerRepositoryImpl` y `PlayerArtSource` leen el catálogo, las hojas de las capas de un aspecto y los bytes de los atlas de unos clips;
    - `LoadPlayerCatalog` pasa los tests de éxito, error y vacío (que es un Failure);
    - `LoadPlayerLookArt` carga las hojas y los atlas residentes de un aspecto;
    - `LoadPlayerClipArt` carga los atlas de un clip;
    - si falta o no se puede leer la hoja o un atlas, el `PlayerArtFailure` nombra la capa;
    - un error inesperado del repositorio se convierte en Failure;
    - los dobles reutilizables quedan en `test/support/mock_player_repository.dart`.
  - Nota (12 dic 2026): el repositorio expone `loadCatalog`, `loadSheet(capa)` y `loadAtlas(capa, archivo)` (como el de animales) en vez de `loadLookSheets`/`loadClipBytes` del plan: qué atlas necesita cada clip lo decide el dominio (`LayerArtReader.atlasFiles`), que además comprueba modelo, fps, fotogramas por dirección contra el catálogo y que cada fotograma esté dentro de un atlas declarado; los vacíos no piden atlas y cada atlas se lee una vez. Entidades `PlayerLayerArt`, `PlayerLookArt` (con `sheets`) y `PlayerClipArt`; `LoadPlayerClipArt` reutiliza las hojas ya leídas del aspecto. Arte en `assets/player/<modelo>.json` y `assets/player/<atlas>` (carpeta plana). 3045 tests.

- [x] **T10. `PlayerChannel`, casos de uso de petición y DI.** RF-18, RF-23, RF-24, RF-28
  - Hecho cuando:
    - `PlayerHandle` y `PlayerChannel` (attach y detach, un solo jugador) existen;
    - `PlayPlayerAnimation` pasa los tests sin jugador (`NoPlayerFailure`), con una herramienta inválida, con la herramienta por defecto y con un ticket cuyos `started` y `finished` se completan;
    - `ChangePlayerLook` devuelve el Failure con la capa;
    - `SetPlayerTired` funciona;
    - `core/di/register_player.dart` registra en los dos sabores las fuentes, el repositorio, el canal único y los casos de uso, antes de `register_controls_test`;
    - un test de cableado en dev y en prod resuelve todo;
    - `flutter test`, `flutter analyze` y `dart format .` salen limpios, con la cobertura de dominio ≥ 80 %.
  - Nota (12 dic 2026): `lib/features/player/domain/player_channel.dart` con `PlayerHandle` (`catalog`, `play`, `changeLook`, `setTired`), `PlayerChannel` (gana el último en engancharse; `detach` solo suelta al actual) y `PlayerAnimationTicket` (`started` = Future<bool>: false si terminó sin empezar; `finished` = Future<FinishReason>) con `PlayerAnimationTicketController` para que el actor de la 010c lo complete una sola vez. `PlayPlayerAnimation` comprueba la herramienta contra el catálogo del jugador y pasa la herramienta por defecto; `ChangePlayerLook(PlayerLook)` y `SetPlayerTired(bool)`; todos dan `NoPlayerFailure` sin jugador y `UnexpectedFailure` si el jugador lanza. `registerPlayer` va en `configureDependencies` tras `registerHomeTest` y antes de los registros extra (donde está `register_controls_test`). Test de cableado `test/core/di/player_wiring_test.dart` en dev y prod. 3069 tests; cobertura dominio 96,9 %, global 96,6 %.

## Revisión
- 1.ª pasada del reviewer (12 dic 2026): CAMBIOS PEDIDOS. Obligatorio: tras terminar una animación pedida, el jugador volvía a la dirección del movimiento en el fotograma siguiente. Arreglado: en reposo mantiene la dirección pedida hasta que vuelve a moverse (test que avanza varios fotogramas quieto). Opcionales hechos: un JSON de capa que no se entiende también se registra; la fila del repositorio en el plan describe la API real. Opcionales sin hacer: comparador de `LayerOrder` con capas con y sin profundidad mezcladas, `fps` distinto de 12 solo lo vigila el test de datos reales, herramienta repetida en una animación, `PlayerArtIndex` sin uso en producción, NaN o rampa de menos de 2 colores en `RampSampler` (inalcanzable con catálogo validado), margen compartido entre fotogramas en `BakeLayout` (anotarlo para la 010c).
