# Datos de diseño

Los valores de juego (tiempos, precios, edades, recetas…) viven en `assets/data/*.json`, nunca en el código. Diseño puede cambiarlos sin tocar Dart. Cada archivo tiene su esquema en `assets/data/schemas/<nombre>.schema.json`.

## Archivos
| Archivo | Qué es |
|---|---|
| `time_rules.json` | Reglas del tiempo: `stepMinutes` (paso de simulación), `maxCatchUpDays` (tope de ausencia) y `autosaveSeconds` (intervalo del autoguardado). Todos enteros positivos |
| `map_rules.json` | Reglas del mapa: `tileWidth` y `tileHeight` (tile lógico, 128 × 64), `renderScale` (el arte y el archivo de Tiled miden el doble: 2), `testObjectBaseTiles` (ancho de la base del objeto de prueba, en tiles) y `cameraMarginTiles` (margen entre la zona transitable y el borde de lo que la cámara puede mostrar, en altos de tile; con el tile de 128 × 64, 2 son 128 px y nunca menos de medio ancho de tile, 64 px, para no llegar a las muescas de los bordes de un mapa escalonado) |
| `controls_rules.json` | Reglas de los controles: el joystick (`joystickBaseDp` 112, `joystickThumbDp` 48, `joystickRestOpacity` 0,4, `restZoneDp` 128), el dedo (`holdMilliseconds` 200 y `tapSlopDp` 8 distinguen un toque corto de mantener), las velocidades (`walkTilesPerSecond` 1,6, `runTilesPerSecond` 3,5, `walkTiredTilesPerSecond` 0,96 = 0,6 × caminar, caminar sin energía de la spec 010, nunca más rápido que caminar, `runTiltThreshold` 0,5 es la inclinación desde la que se corre), la búsqueda de camino (`pathCellTiles` 0,5, el lado de la celda de la rejilla: con 0,5 se encuentra todo paso de 1 tile o más, pero puede no encontrarse uno de entre 0,5 y 1 tile aunque el objeto quepa; con la mitad de la base del objeto, 0,25, se encuentran todos; y `stuckSeconds` 0,5) y el perro de prueba (`dogMinTiles` 2, `dogMaxTiles` 3, `dogTilesPerSecond` 4, `dogRepathSeconds` 0,5). Valores de partida del prototipo: se ajustan a mano |
| `camera_rules.json` | Reglas de la cámara: `zoom` 1, `settleSeconds` 0,3 (tarda eso en recorrer el 98 % del camino hasta lo que sigue), `centralZoneFraction` 0,5 (parte del ancho y del alto de la pantalla que ocupa la zona central), `snapDp` 0,5 y `followerWeight` 0,25 (peso del perro en el punto que sigue la cámara; el del jugador es el resto) |
| `animal_art.json` | Arte de los animales (spec 008): `rules` (`fps` 12, `idleBelowTilesPerSecond` 0,1, `playbackMin` 0,8 y `playbackMax` 1,2, `directionHysteresisDegrees` 10, sombra `shadowWidthRatio` 0,7, `shadowHeightRatio` 0,35 y `shadowOpacity` 0,35, `cullMarginTiles` 1, `strideTolerance` 0,1) y `animals` (`id`, `model` = nombre del modelo exportado, `heightTiles` y la velocidad nominal de cada animación: `tilesPerSecond` propia o `controlsRule` = una regla de `controls_rules.json`, para que un cambio de velocidades llegue a la animación; todos tienen `idle` y `walk`) |
| `world_scenes.json` | Escenas del juego (spec 008): `hen` (reposo 2-6 s, `walkMaxTiles` 3, comer 1-3 s, pesos 50/30/20 de la siguiente actividad, `recomputeSeconds` 2, `separationTiles`) y `scenes` (`id` = mapa, `henCount` de 0 a 29 y `seed`) |
| `world_time.json` | Estaciones, luz y clima (spec 009, GDD §5): `seasons` (`northStarts` = día de inicio de cada estación en el norte, `"MM-DD"`, nunca el 29 de febrero; `southCountries` = países del sur, ISO en mayúsculas), `light` (`transitionMinutes` 60, `seasonFadeMinutes` 10, `returnFadeSeconds` 1 y por estación `sunrise`/`sunset` `"HH:MM"` = mitad de la transición y cuatro puntos `night`/`dawn`/`day`/`dusk` con `color` `"#RRGGBB"` e `intensity` 0-1), `weather` (`fadeMinutes` 10, `changeWindow` `from`/`to`, `factors` por clima y por estación `changeProbability` y `probabilities` que suman 1) y `effects` (`rain`, `storm` con `flash`, `snow`, `fog`). **No se valida en el arranque**: si una parte es inválida se registra el error y esa parte usa sus valores por defecto fijos en el código (luz neutra, fechas del norte, siempre soleado, sin efectos); sin una lista del sur válida, además de las fechas del norte, el clima es siempre soleado (RF-43). La validación completa (horas, colores, sumas, nieve solo en invierno) la hace su fuente al cargarlo |
| `player_catalog.json` | Catálogo del jugador (spec 010, GDD §6 y §13): `fps` 12; `silhouettes` (s1, s2); `skinTones` (tone-1 a tone-6) y `hairColors` (black, dark-brown, brown, red, blonde, grey), cada uno con `id` y `ramp` = de 3 a 5 colores `"#RRGGBB"` equiespaciados de oscuro a claro (provisionales: se ajustan en la revisión de arte); `hairstyles` (8), `outfits` (12) y `tools` (8), listas de ids; `defaultLook` (silueta, tono, peinado, color, conjunto) y `animations` (las 18, con `id`, `seconds` —las de una vez entre 0,6 y 1,2—, `loop` y `tools`, la primera por defecto). Va en los dos sabores. Los textos de cada opción están en las ARB, por su id. La validación completa (recuentos del GDD, rampas, herramientas, aspecto por defecto, duraciones y el índice del arte) la hace su fuente al cargarlo |
| `animals`, `crops`, `recipes`, `prices`, `neighbors`, `schedules`, `quests` | Colecciones: `{ "schemaVersion": 1, "items": [ … ] }` |

**Los registros actuales de las siete colecciones son de ejemplo** (un `id` y un número cualquiera): solo prueban el mecanismo de carga y validación. El contenido real llega con las funcionalidades de cada colección, que ampliarán el esquema a la vez que el JSON. Textos para el jugador: no van aquí, van en los ARB (es, en).

## Esquemas: subconjunto de JSON Schema
Los entiende `SchemaValidator` (`lib/features/design_data/domain/validation/schema_validator.dart`); no se usa ningún paquete de JSON Schema.

| Palabra | Significado |
|---|---|
| `type` | `object`, `array`, `string`, `integer`, `number`, `boolean` o `null`. `integer` no admite decimales |
| `required` | Lista de campos obligatorios de un objeto |
| `properties` | Esquema de cada campo conocido |
| `items` | Esquema de cada elemento de una lista |
| `enum` | Lista de valores permitidos |
| `minimum`, `maximum` | Límites (incluidos) de un número |
| `additionalProperties` | Con `false`, un campo que no está en `properties` es un error |

El validador devuelve **todos** los problemas, cada uno con archivo, campo (por ejemplo `items[0].price`) y motivo.

## Quién valida
- **CI:** `test/design_data/design_data_files_test.dart` lee del disco todos los archivos y falla si alguno no cumple su esquema, si un archivo no tiene esquema o si sobra un esquema (RF-49). Un JSON roto bloquea la integración.
- **Arranque (dev y prod):** `StartupBloc` valida los datos al abrir la app. En dev se muestra el detalle; en prod se registra y se muestra una pantalla de error genérica (RF-23 a RF-25).

## Añadir o cambiar un archivo
1. Crea o edita `assets/data/<nombre>.json` y `assets/data/schemas/<nombre>.schema.json` (siempre los dos).
2. Ejecuta `flutter test test/design_data` para comprobarlo.
