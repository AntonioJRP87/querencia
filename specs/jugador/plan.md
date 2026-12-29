# Plan — Spec 010: personaje jugador por capas y sus animaciones
Estado: aprobado (12 dic 2026)

Spec: [spec.md](spec.md), aprobada el 12 dic 2026. Jira: QUER-45 (QUER-182, 183 y 184).

Skills: sdd, feature-flame y tests-flame (lib/game y su dominio). Herramienta de exportación: tools/blender, specs 006, 007 y 008.

## 0. Viabilidad: lo primero que hay que decidir

Estas estimaciones salen del jugador de prueba de la 008 (lienzo de 1024, una pieza):
- **Área por fotograma** (recortado y con margen): reposo 30,6 k px, caminar 44,1 k px y correr 44,2 k px.
- **Atlas:** los 256 fotogramas ocupan 38,2 MiB de rectángulos, 40,3 MiB en atlas.
- **Disco:** 28 KB de PNG por fotograma.
- **Render en el CI:** unos 12 s por fotograma.

El arte final, con pelo y ropa, será igual o algo mayor.

### 0.1 Fotogramas
Con la tabla de duraciones del apartado 6, cada capa completa (cuerpo, rasgos, ropa y pelo) tiene:
- 230 fotogramas por dirección;
- **1840 fotogramas** en las 8 direcciones.

Las herramientas tienen 96 fotogramas por dirección (sus 7 animaciones, más la pala en cavar), 768 en total.

### 0.2 Memoria (RNF-1: 64 MB)

| Forma de cargar el aspecto | Texturas estimadas |
|---|---|
| Spec literal (RF-21): todas las animaciones, capas sueltas teñidas en el juego | ≈ 590 MiB |
| Todas las animaciones, con las capas ya combinadas en un atlas por aspecto («horneado») | ≈ 280 MiB |
| **Propuesta D-1:** horneado; residentes reposo, caminar (o caminar sin energía) y correr en 8 direcciones; el resto por demanda y solo en la dirección pedida | **≈ 44 MiB en régimen y ≈ 56 MiB de pico** |

**Ninguna forma que cargue las 18 animaciones cabe en 64 MB** con sprites al doble de resolución (GDD §13) y sin texturas comprimidas, que quedan fuera de alcance. El riesgo de memoria de la spec se cumple, así que el plan propone D-1, que cambia RF-21.

Detalle de D-1:
- **Residentes horneados:**
  - reposo: 96 × 31 k px → 11,4 MiB;
  - caminar: 96 × 44 k px → 16,2 MiB;
  - correr: 64 × 44 k px → 10,8 MiB;
  - total: 38,4 MiB, o 43,7 MiB con caminar sin energía en lugar de caminar (128 fotogramas).
- **Por demanda:**
  - una animación de una vez en una dirección: ≤ 14 fotogramas, ≈ 2,4 MiB;
  - dormir: 24 fotogramas tumbado, ≈ 5,5 MiB.
- **Transitorio al hornear un clip:** sus 4-5 capas en gris más las copias teñidas, ≈ 6 MiB.
- **Pico:** ≈ 56 MiB, un margen del 12 %. Si el arte final ocupa un 15 % más que el jugador de prueba, el margen desaparece; por eso el piloto (apartado 9) lo mide antes de producir el catálogo.
- **Si el piloto supera 64 MB:** la palanca es renderizar el jugador a 1,5× en lugar de 2× (lienzo de 768), con −44 % de memoria. Cambia una regla del GDD (§13, «sprites al doble»), así que se pregunta antes.
- **Pico durante un cambio de aspecto en el selector dev:** conviven el aspecto viejo y el nuevo (RF-23 obliga a conservar el viejo hasta tener el nuevo), ≈ 88 MiB durante 1-2 s. Se propone medir RNF-1 en régimen y dejar este pico solo informado, porque solo pasa en dev. Crear personaje (QUER-46) no cambia el aspecto con el mapa abierto.

### 0.3 Disco y tamaño de la app (riesgo nuevo, no estaba en la spec)

| Capas | Cálculo | PNG |
|---|---|---|
| Cuerpo | 2 × 1840 × ~22 KB | 81 MB |
| Rasgos | | 4 MB |
| Ropa | 24 × 1840 × ~22 KB | 971 MB |
| Pelo | 16 × 1840 × ~8 KB | 236 MB |
| Herramientas | | 3 MB |
| **Total** | | **≈ 1,3 GB** |

Ese arte va en prod (RF-28) y en el repositorio, que versiona el arte (decisión de la 008).

**Problemas:**
- Google Play admite 200 MB en la descarga base.
- Cada exportación completa añadiría ~1,3 GB al historial de git.

**Decisión de la puerta del piloto (14 dic 2026, dueño del producto):**
- El arte del piloto vale como punto de partida.
- Formato de entrega: **WebP sin pérdida** (−31 %, mismos píxeles, RF-15 intacto). WebP con pérdida queda descartado: no pasa RF-15 ni a q98.
- Ninguno cabe en los 200 MB de Google Play (≈ 0,73 GiB): el reparto del arte en paquetes de activos queda para más adelante, como spec aparte, cerca de la publicación.
- **Antes de producir el catálogo (010d) se implementa el render por recuadro** (≈ 34 h de ejecutor y ≈ 2 h de reloj frente a ≈ 267 h y ≈ 13 h). Es trabajo nuevo de la herramienta, con su tarea en la 010d o antes.
- La escala del GDD (sprites al doble) no cambia: la memoria cabe (≈ 50 MiB de pico).
- Pendiente de confirmar con el dueño del producto: que la revisión del piloto no cuenta como ronda de revisión del catálogo.

**Propuesta D-2:**
- El arte solo se versiona tras la aprobación final. Las rondas de revisión usan artefactos del CI.
- El formato de entrega lo decide el piloto, con tamaños reales, entre estas opciones:
  - **WebP sin pérdida:** ≈ −25 %; RF-15 sigue midiéndose sobre los mismos píxeles.
  - **WebP con pérdida (q 90):** ≈ −80 %; RF-15 se mide antes de codificar y la calidad la juzga el dueño del producto.
  - **Reparto con Play Asset Delivery y su equivalente en iOS:** trabajo nativo, otra spec.
- Flutter decodifica WebP en Android e iOS y Pillow (ya aprobado en el CI) lo escribe, así que no hay dependencias nuevas.

### 0.4 Tiempo de CI (RNF-3)

Renders totales:
- capas completas: 44 × 1840 = 81 000;
- herramientas: 768;
- referencias de RF-15: 3 aspectos × 230 × 2 direcciones = 1380;
- **total: ≈ 83 000 renders.**

A ~11 s de media son ≈ 250 horas de ejecutor, unos **260 trabajos de ≤ 60 min**. Con 20 trabajos en paralelo (repositorio público, plan gratuito) es **≈ 12-13 h de reloj por catálogo completo**: no cabe en 60 minutos de reloj, así que se informa y decide el dueño del producto (RNF-3).

Palancas (las mide el piloto):
- 24 muestras en lugar de 48, con eliminación de ruido: ≈ −40 % (medido: −14 %);
- render limitado al recuadro de cada capa (pelo, rasgos y herramientas son pequeños);
- menos fotogramas de referencia.

Con ellas se estimaba ≈ 6 h. **Medido en el piloto (14 dic 2026):** 24 muestras ahorra solo ≈ 14 % y el recuadro entre el 83 y el 97 %: ≈ 34 h de ejecutor y ≈ 2 h de reloj con el recuadro, frente a ≈ 267 h y ≈ 13 h hoy (ver `specs/010b2-jugador-piloto/mediciones.md` y la decisión de la puerta del piloto, más abajo en D-2).

### 0.5 Cambios que este plan pide a la spec (aplicados el 12 dic 2026)
Se aplican con /sdd-change si se aprueba el plan, y antes de las tareas.

| RF o RNF | Cambio |
|---|---|
| RF-21 | Se cargan las animaciones de movimiento del aspecto actual en las 8 direcciones. Las demás se cargan al pedirlas, en la dirección pedida, y el caso de uso avisa cuando empiezan. |
| RNF-1 | Se mide en régimen. El pico durante un cambio de aspecto en dev solo se informa. |
| RF-3 | «Arte presente» se comprueba contra un índice del arte que genera el CI. Así no se leen los 52 JSON al arrancar. |
| Casos límite | Una animación de una vez pedida empieza cuando su clip está horneado (≈ 50-150 ms). |
| Nuevo riesgo | Tamaño de la app y del repositorio (D-2). |

## 1. Visión general
El trabajo tiene tres partes:
1. **Herramienta de exportación** (Python y Blender, en el CI). Produce cada capa por separado con su profundidad por fotograma. También produce los renders de referencia, las comprobaciones bloqueantes y las láminas.
2. **Dominio y datos** (Dart). Contienen el catálogo, el aspecto, qué capas y qué rampa tocan a cada capa, el orden de dibujo por fotograma, la máquina de animaciones y la carga.
3. **Juego** (Flame). Al cargar un aspecto, tiñe con el shader y hornea las capas de cada clip en un atlas; después dibuja una sola imagen por fotograma, como un animal de la 008.

La parte de desarrollo añade el selector, el visor, el interruptor «sin energía» y la elección de jugador en el panel de medición.

## 2. Archivos por capa

### 2.1 Dominio: `lib/features/player/domain`

| Archivo | Responsabilidad | RF |
|---|---|---|
| `entities/player_animation.dart` | `enum PlayerAnimation` con las 18 animaciones y su nombre de cable: idle, walk, run, walk-tired, sleep, dig, sow, water, harvest, gather, milk, shear, brush, pet, cook, eat, talk, celebrate. | RF-2, RF-5 |
| `entities/player_catalog.dart` | `PlayerCatalog` con siluetas, tonos de piel, peinados, colores de pelo, conjuntos, herramientas, animaciones (`PlayerAnimationSpec`: animación, segundos, bucle, herramientas, la primera por defecto) y aspecto por defecto. También `ColorRamp` (id y 3-5 colores) y `Rgb`. Todo Equatable. | RF-1, RF-2 |
| `entities/player_look.dart` | `PlayerLook`: silueta, tono de piel, peinado, color de pelo y conjunto. | RF-1, RF-27 |
| `entities/player_layer.dart` | `enum LayerKind` (body, features, outfit, hair, tool) y `PlayerLayer(kind, modelId)`. El nombre del modelo de arte se forma en un solo sitio: `player-body-s1`, `player-features-s1`, `player-outfit-workwear-s1`, `player-hair-short-s1`, `player-tool-hoe`. | RF-5, RF-13 |
| `entities/player_art_index.dart` | `PlayerArtIndex`: por modelo, las animaciones con sus direcciones y el número de fotogramas. Lo genera el CI. | RF-3 |
| `entities/player_look_art.dart` | Las hojas (`SpriteSheet` de animal_art) de las capas de un aspecto y los bytes de los atlas de los clips pedidos. | RF-21, RF-22 |
| `entities/player_failures.dart` | `PlayerCatalogFailure(issues)`, con cada incidencia como archivo, campo y motivo; `EmptyPlayerCatalogFailure`; `PlayerArtFailure(layer, cause)`; `NoPlayerFailure`, cuando no hay mapa abierto. | RF-3, RF-22, RF-23 |
| `services/player_layers.dart` | `layersFor(look, animation, tool)` devuelve las capas del clip: cuerpo, rasgos, ropa, pelo y, si la animación la lleva, la herramienta elegida. | RF-5, RF-13 |
| `services/tint_resolver.dart` | `rampFor(layer, look, catalog)`: rampa de piel para el cuerpo, rampa de pelo para el pelo y `null` para el resto. | RF-14, RNF-5 |
| `services/ramp_sampler.dart` | `colorAt(luminance, ramp)`, por tramos lineales entre colores equiespaciados. Es la referencia del shader y del Python, comprobada con un vector común. | RF-14 |
| `services/layer_order.dart` | `orderFor(frames)`: el cuerpo primero; después el resto, del más lejano al más cercano según la profundidad exportada; los empates siguen el orden fijo rasgos < ropa < pelo < herramienta. | RF-13 |
| `services/player_animation_state.dart` | Máquina de estados pura, con el tiempo inyectado como `dt`: movimiento (RF-19 con «sin energía»), animación de una vez en curso, fin y vuelta a reposo, interrupción por movimiento y pausa. | RF-16, RF-18, RF-19, RF-26 |
| `services/bake_layout.dart` | Para un clip: la caja unión de las capas de cada fotograma en el lienzo común, el empaquetado en estantes del atlas horneado, el desplazamiento y el pivote de cada fotograma horneado. | RF-17, RNF-1 |
| `services/resident_clips.dart` | Qué clips son residentes (movimiento × 8 direcciones, con caminar o caminar sin energía) y cuál se pide por demanda. | RF-21 (D-1), RNF-1 |
| `repositories/player_repository.dart` | `loadCatalog()`, `loadSheet(capa)` y `loadAtlas(capa, archivo)`, como el repositorio de animales. Qué atlas necesita cada clip lo decide el dominio (`services/layer_art_reader.dart`), que también comprueba la hoja contra el catálogo (cambio de la 010a T9). | RF-2, RF-21 |
| `player_channel.dart` | `PlayerHandle`, una interfaz que implementa el jugador del juego: `changeLook`, `play` y `setTired`. Junto a ella, `PlayerChannel` (attach y detach), por donde los casos de uso llegan al jugador del mapa abierto. | RF-18, RF-23, RF-24 |
| `usecases/load_player_catalog.dart` | Devuelve `Either<PlayerCatalogFailure, PlayerCatalog>`; un catálogo vacío es un Failure. | RF-2, RF-3 |
| `usecases/load_player_look_art.dart` | Carga las hojas y los atlas residentes de un aspecto. Un fallo nombra la capa. | RF-21, RF-22 |
| `usecases/load_player_clip_art.dart` | Carga los atlas de las capas de un clip por demanda. | D-1 |
| `usecases/play_player_animation.dart` | Recibe `PlayerAnimationRequest(animation, direction?, tool?)` y devuelve `Either<Failure, PlayerAnimationTicket>`, con `started` y `finished` como Future. Es el único camino para pedir animaciones. | RF-18 |
| `usecases/change_player_look.dart` | Pide al jugador el aspecto nuevo y devuelve un Either con la capa que falló. | RF-23, RF-25 |
| `usecases/set_player_tired.dart` | El interruptor «sin energía». | RF-19, RF-24 |

`SpriteFrame` (animal_art) gana `depth` (opcional, en tiles) y la marca `empty`, porque una capa puede no verse en una dirección: los rasgos de espaldas, por ejemplo. El lector de la hoja la acepta. Los animales no cambian.

### 2.2 Datos: `lib/features/player/data`

| Archivo | Responsabilidad | RF |
|---|---|---|
| `datasources/player_catalog_source.dart` | Lee `assets/data/player_catalog.json` y `assets/player/player_art_index.json`, y valida todo acumulando incidencias. | RF-2, RF-3 |
| `datasources/player_art_source.dart` | Lee el JSON de cada capa (`assets/player/<modelo>.json`) y los bytes de sus atlas. | RF-21, RF-22 |
| `repositories/player_repository_impl.dart` | Implementa el repositorio. Un error inesperado se convierte en Failure. | RF-3, RF-22 |

Validación (RF-3):
- ids únicos;
- recuentos del GDD (2, 6, 8, 6, 12 y 8 herramientas);
- 18 animaciones, una por valor del enum;
- rampas de 3 a 5 colores `#RRGGBB`;
- herramientas citadas que existen;
- aspecto por defecto existente;
- animaciones de una vez entre 0,6 y 1,2 s;
- `segundos × 12` entero;
- en el índice:
  - están los 52 modelos;
  - cada capa completa tiene las 18 animaciones en 8 direcciones;
  - cada herramienta tiene las suyas;
  - el número de fotogramas es `segundos × 12`.

Todos los problemas salen juntos y nombran archivo, campo y motivo.

`controls` cambia (RF-4):
- `ControlsRules` gana `walkTiredTilesPerSecond` (freezed: build_runner, [DEV]);
- `controls_rules.json` gana 0,96;
- la fuente lo valida: mayor que 0 y menor o igual que caminar.

### 2.3 Juego: `lib/game/player`

| Archivo | Responsabilidad | RF |
|---|---|---|
| `shaders/player_ramp.frag` (raíz del proyecto) | Lee un píxel del atlas gris, quita la premultiplicación, mapea la luminancia a la rampa (uniformes: hasta 5 colores y su número) y vuelve a premultiplicar. Se declara en `pubspec.yaml` bajo `flutter: shaders:`, que no es una dependencia. | RF-14 |
| `ramp_tinter.dart` | Carga una vez el `FragmentProgram` y tiñe un atlas entero en otra imagen (un dibujo por atlas). | RF-14 |
| `player_baker.dart` | Hornea un clip: tiñe el cuerpo y el pelo, dibuja en un `PictureRecorder` las capas de cada fotograma en el orden de `LayerOrder`, en la posición que da `BakeLayout`, y llama a `toImage`. Libera los grises. Devuelve un `SpriteSheet` de un clip con su imagen. | RF-13, RF-14, RF-16, RF-17 |
| `player_art_cache.dart` | Guarda los residentes horneados y un clip por demanda (el último pedido). Lleva el contador de bytes (`w × h × 4`), que suma al de `SceneStats`. `dispose` libera todo. | RF-21, RNF-1 |
| `player_actor.dart` | Extiende `GroundActorComponent`. Dibuja el fotograma horneado con `AnimalSpriteComponent`: una imagen y una posición redondeada al píxel físico. Usa `PlayerAnimationState`, sombra en el suelo, contorno, recorte y pausa en segundo plano como `AnimalActor`. Implementa `PlayerHandle`: `changeLook` hornea el aspecto nuevo y cambia de golpe, en el mismo fotograma; si falla, conserva el viejo y devuelve el Failure. | RF-16 a RF-19, RF-23, RF-26 |
| `controls_game.dart` (cambia) | Crea `PlayerActor` si recibe el arte del jugador; si no, la cápsula. Lo engancha al `PlayerChannel` al cargar y lo suelta en `onRemove`. Con «sin energía» activo, caminar usa `walkTiredTilesPerSecond`; correr no cambia (lo decidirá QUER-48). En dev y solo para medir, admite el jugador de prueba de una pieza (`AnimalActor 'player'`). | RF-17, RF-19, RNF-2 |

### 2.4 Presentación: `lib/features/player/presentation` (lo marcado con dev solo existe en dev)

| Archivo | Responsabilidad | RF |
|---|---|---|
| `player_texts.dart` | De id a ARB: tonos, peinados, colores, conjuntos, herramientas, animaciones y direcciones. | RF-29 |
| `bloc/player_debug_bloc.dart`, `_event.dart`, `_state.dart` (dev) | Selector, visor e interruptor. Ver el apartado 4. | RF-23 a RF-27 |
| `widgets/player_debug_button.dart` (dev) | Botón «Jugador» en el mapa grande que abre la hoja sin salir del mapa. | RF-24, RF-25 |
| `widgets/player_debug_sheet.dart` (dev) | Hoja inferior con tres pestañas: Aspecto (5 selectores; los tonos y colores con su muestra de color; botón Aplicar), Animaciones (18 botones, 8 direcciones y la herramienta de cavar: azadón o pala) y Energía (interruptor). | RF-24, RF-26 |

`controls` también cambia:
- `ControlsTestBloc` carga el catálogo y el aspecto por defecto en la pantalla de carga. `Ready` gana `playerArt`; un fallo va a `MapErrorView`, que en dev nombra la capa (RF-21, RF-22).
- `MeasurementBloc` y su panel ganan un chip «Capas» / «Prueba» para RNF-2 (dev).
- `ControlsGameView` pone el botón del jugador (dev) y muestra el aviso de RF-23 como `SnackBar`.

### 2.5 Navegación y DI
- **Rutas:** no hay ninguna nueva. La hoja se abre sobre el mapa grande.
- **`core/di/register_player.dart`** (cambio en `core/`, a aprobar con el plan), en los dos sabores: fuentes, repositorio, `PlayerChannel` (único), `LoadPlayerCatalog`, `LoadPlayerLookArt`, `LoadPlayerClipArt`, `PlayPlayerAnimation`, `ChangePlayerLook` y `SetPlayerTired`. Va antes de `register_controls_test`.
- **`register_debug_tools`:** registra `PlayerDebugBloc` como factory.
- **Juego:** no se registra (feature-flame). Recibe el arte por constructor.

### 2.6 Fuera de Dart

**`assets/data/player_catalog.json` y su esquema** (`assets/data/schemas/`):
- siluetas, tonos con rampa, peinados, colores con rampa, conjuntos, herramientas, aspecto por defecto y animaciones (segundos, bucle, herramientas);
- las rampas iniciales son propuestas y se ajustan en la revisión de arte (RNF-6).

**`assets/player/`**, en los dos sabores y en una sola carpeta (una entrada en pubspec):
- `player_art_index.json`;
- `<modelo>.json`;
- los atlas.

El jugador de prueba sigue en `assets/sprites/test-player` (dev) para RNF-2.

**`ci.yml`, comprobación de prod:**
- sigue fallando si entra `assets/sprites/`;
- falla también si falta `assets/player/player_art_index.json`.

**Esquema de Drift:** no cambia (RF-27: el aspecto no se guarda).

**ARB es/en:** apartado 7.

## 3. Herramienta de exportación (tools/blender)

### 3.1 Producción de cada capa

**Escena:** un solo generador `models/player/build.py` construye, por silueta, un .blend con:
- el armazón común;
- el cuerpo, con la piel en gris;
- los rasgos;
- los 12 conjuntos;
- los 8 peinados, con el pelo en gris;
- las 8 herramientas emparentadas a `hand_r`.

Cada pieza va en su colección (`Body`, `Features`, `Outfit_<id>`, `Hair_<id>`, `Tool_<id>`).

**Render de una capa:**
- La colección de la capa es visible.
- El cuerpo hace de **holdout** para todas las capas que no son el cuerpo: lo que el cuerpo tapa ya no está en la capa. Por eso el cuerpo puede dibujarse siempre el primero.
- El resto de colecciones no se renderiza.

**Profundidad por fotograma** (RF-13):
- cada capa exporta en cada fotograma `depth`, la distancia a la cámara del centro de la caja de sus objetos evaluados, en tiles y con 3 decimales;
- el juego y el Python ordenan con la misma regla (`LayerOrder`).

Alternativa descartada: un orden fijo por fotograma sacado de un aspecto de referencia, porque falla con otro peinado o conjunto.

**Fotogramas vacíos:** si la capa no tiene píxeles en un fotograma (rasgos de espaldas), se escriben como `{"empty": true}`, igual que la sombra vacía de la 006.

**Atlas por clip:** el manifiesto admite `atlas_group: "clip"`, que empaqueta por separado cada animación y dirección con el nombre `<modelo>_<animación>_<dirección>_body_NN`. El juego carga solo los atlas del clip que hornea, y el límite de 99 atlas se aplica por grupo.

### 3.2 Archivos de la herramienta

**`sprite_export/` (lógica pura y tests con pytest; cobertura 100 % como hasta ahora):**

| Archivo | Responsabilidad | RF |
|---|---|---|
| `manifest.py` y `validation.py` (cambian) | Campos `atlas_group`, `holdout` (colecciones), `depth` (bool) y `layer` (tipo y variante). | RF-5, RF-13 |
| `naming.py`, `pipeline.py`, `atlas_json.py` y `exported.py` (cambian) | Grupos por clip, `depth` por fotograma y fotogramas vacíos. | RF-5, RF-13 |
| `ramp.py` | La misma regla que `RampSampler`, con el vector `test/fixtures/player/ramp_vector.json` común con Dart. | RF-14 |
| `layers.py` | Coherencia entre capas: mismos fotogramas, duración, pivote y lienzo por animación y dirección. | RF-9 |
| `compose.py` | Composición neutra desde las capas exportadas: devuelve el recorte al lienzo, ordena por profundidad y compone con «over». Opcionalmente tiñe para las láminas. | RF-12, RF-15 |
| `reference.py` | Compara con el render de referencia donde el alfa es mayor que 0: diferencia media ≤ 2/255 y ≤ 1,25 % de píxeles con diferencia mayor de 24/255 (era 1 %; 010f, T8). | RF-15 |
| `player_sheets.py` | Láminas de peinados × colores, de conjuntos y de tonos, láminas por capa y GIF del aspecto por defecto (s y ne). | RF-12 |
| `player_index.py` | Genera `player_art_index.json` a partir de los JSON de las capas. | RF-3 |
| `model_measure.py` (cambia) | `player_layer_checks`: altura de coronilla a suela sin pelo, en reposo, dirección s y fotograma 0, de 2 tiles ± 5 % (bloquea); 7 cabezas (informa); zancada de walk, run y walk-tired ± 10 %. | RF-7, RF-20 |
| `quality.py` y `vertical.py` (cambian) | Las 6 comprobaciones de la 007 por capa. Cambios: bloques lisos y contorno pasan a «no aplica» (cuentan como OK, con el motivo) si la capa no tiene ningún bloque opaco de 16 px, como los rasgos o una herramienta fina; los fotogramas vacíos se admiten solo en rasgos, pelo y herramientas. | RF-8 |

**`models/player/`** (Blender, por script como el perro y la gallina):
- `layout.py`: números puros de las 2 siluetas, 2 tiles;
- `anatomy.py`, `rig.py` y `gait.py`: se reutiliza la zancada del jugador de prueba más caminar sin energía;
- `animations/`: las 18; las de una vez con claves de pose; dormir tumbado y respirando;
- `features.py`;
- `outfits/`: 12, ajustados a cada silueta;
- `hair/`: 8, con las partículas de la 007 (`common/fur.py`), en gris;
- `tools/`: 8;
- `materials.py`: grises con el rango de luminancia completo;
- `layers.py`: la lista de las 52 capas, leída de `assets/data/player_catalog.json`, que es la única fuente de ids, duraciones y herramientas.

**`ci/`:**

| Script | Qué hace | RF |
|---|---|---|
| `player_plan.py` | Calcula la matriz a partir de los archivos cambiados. Un cambio en `outfits/workwear.py` exporta `outfit-workwear-s1` y `outfit-workwear-s2`; un cambio común (armazón o animaciones) exporta todo. Divide cada capa en trozos de animaciones de ≤ 60 min. | RF-11, RNF-3 |
| `player_manifest.py` | Escribe el manifiesto de una capa y un trozo. | |
| `player_merge.py` | Une los trozos de cada capa en su JSON y sus atlas. | |
| `player_review.py` | Coherencia (RF-9) y referencia (RF-15) de las muestras afectadas: las capas cambiadas salen de los artefactos y las demás de `assets/player`. También láminas, GIF e índice, y un resumen Markdown. | RF-9, RF-11, RF-12, RF-15 |

**Workflow `.github/workflows/sprites-export-player.yml`:**
1. `plan`;
2. `export-*`: matrices separadas por tipo para no pasar de 256 trabajos cada una; timeout de 60 min; `--keep-raw`;
3. `reference`: los 3 aspectos de muestra, en trozos;
4. `merge`;
5. `review`.

Todo con las acciones ya aprobadas. `sprites-export.yml` excluye `models/player/`.

**`tool/sync_player_art.sh`:** baja los artefactos de una ejecución a `assets/player/` y anota la procedencia, como `sync_sprites.sh`.

## 4. Interfaz: Bloc de depuración (dev)

`PlayerDebugBloc` usa Equatable, como `WorldTimeDebugBloc`. Recibe `LoadPlayerCatalog`, `ChangePlayerLook`, `PlayPlayerAnimation`, `SetPlayerTired` y `AppLogger`.

| Evento | Efecto |
|---|---|
| `PlayerDebugOpened(currentLook)` | Lee el catálogo y pasa a `Ready`, con el borrador igual al aspecto actual. |
| `LookOptionChanged(kind, id)` | Cambia el borrador. El mapa no cambia. |
| `LookConfirmed` | `applying = true` → `ChangePlayerLook`. Si sale bien, el aspecto aplicado pasa a ser el borrador. Si falla, se conserva el anterior, se pone `failure` (la hoja muestra el aviso de RF-23) y se registra con la capa. |
| `AnimationRequested(animation, direction, tool?)` | `PlayPlayerAnimation`. `playing` vale la animación hasta `finished`, y entonces vuelve a `null`. |
| `TiredToggled(bool)` | `SetPlayerTired`. |

| Estado | Qué se ve |
|---|---|
| `PlayerDebugLoading` | Indicador en la hoja. |
| `PlayerDebugReady(catalog, applied, draft, applying, playing, tired, failure?)` | Selectores con el borrador marcado y muestras de color. «Aplicar» está desactivado mientras `applying` o si el borrador es igual al aspecto aplicado. El botón de la animación en curso se ve resaltado. Interruptor. Aviso si hay `failure`. |
| `PlayerDebugFailed(failure)` | Mensaje de error de catálogo en la hoja (dev). |

`ControlsTestBloc` no cambia de forma. Su `Loading` ya cubre la carga del jugador, y su `Failed` muestra la capa que falla (RF-22).

## 5. Lógica no trivial (pseudocódigo)

**Orden de capas (RF-13)**
```
orderFor(frames: Map<LayerKind, SpriteFrame>):
  visibles = frames sin las vacías
  resto = visibles sin body, ordenado por
          (-depth, rango fijo: features 0, outfit 1, hair 2, tool 3)
  devuelve [body si está] + resto
```

**Rampa (RF-14).** Es la misma en Dart, GLSL y Python.
```
colorAt(L ∈ [0,1], colores c0..c(n-1)):
  x = L × (n − 1); i = min(floor(x), n − 2); t = x − i
  devuelve lerp(c_i, c_(i+1), t)        // por canal, sin redondear
shader: texel premultiplicado → si a = 0: transparente
        L = texel.r / texel.a → rgb = colorAt(L) → (rgb × a, a)
```

**Horneado de un clip (RF-16, RF-17)**
```
bake(look, animation, direction):
  capas = layersFor(look, animation, tool)
  bytes = LoadPlayerClipArt(capas, animation, direction)  // Left → PlayerArtFailure(capa)
  imágenes = decodificar; teñidas = tinter(imagen, rampFor(capa)) si hay rampa
  layout = BakeLayout(hojas de las capas, animation, direction)   // dominio
  recorder: por fotograma f:
    por capa en orderFor(frames de f): drawImageRect(teñida o imagen,
        rect de la capa, layout.destino(f) + offset de la capa − origen de la caja)
  atlas = picture.toImage(layout.ancho, layout.alto); liberar imágenes y teñidas
  devuelve ClipArt(atlas, layout.frames)    // pivote común = el del lienzo
```

**Cambio de aspecto (RF-23, RF-25, caso «a mitad de animación»)**
```
changeLook(nuevo):
  try: residentes = por clip en ResidentClips(tired): bake(nuevo, clip)
       si hay una de una vez en curso: bake(nuevo, ese clip)
  on PlayerArtFailure f: liberar lo horneado nuevo; return left(f)   // el viejo sigue
  cache.swap(residentes); liberar el viejo; return right   // mismo fotograma, sin reiniciar
```

**Máquina de animaciones (RF-18, RF-19, RF-26)**
```
estado: movimiento | unaVez(animación, dirección, t)
advance(dt, velocidad, facing, tired):
  si unaVez y velocidad > umbral: cancelar (finished con interrupted) → movimiento
  si unaVez: t += dt; si t ≥ duración: finished(completed) → reposo en la misma dirección
  si movimiento: AnimationSelector de la 008; walk → walk-tired si tired
fotograma = FrameClock(t, fps 12): igual para todas las capas, porque es una sola imagen
```

**Petición por el caso de uso (RF-18)**
```
PlayPlayerAnimation(req):
  handle = channel.current ?? return left(NoPlayerFailure)
  spec = catálogo[req.animation]; tool = req.tool ?? spec.tools.firstOrNull
  si tool no está en spec.tools: left(InvalidRequest)
  return right(handle.play(animation, direction ?? actual, tool))
  // ticket.started se completa tras hornear el clip; ticket.finished al acabar o al interrumpirse
```

**Matriz por capa cambiada (RF-11)**
```
cambiados = git diff con la base de la PR
si toca común (rig, animations, gait, materials, layout, build, catálogo): todas las capas
si no: capas cuyo archivo de pieza cambió (outfits/<id>.py → outfit-<id>-s1, -s2)
por capa: trozos = repartir animaciones hasta ~50 min estimados (fotogramas × s/render medido)
review: muestras de RF-15 que usan alguna capa cambiada + coherencia de esas capas
```

## 6. Tablas para aprobar

### 6.1 Duraciones a 12 fps (pasan a `player_catalog.json`)

| Animación | Tipo | Fotogramas | Segundos | Herramienta |
|---|---|---|---|---|
| Reposo | bucle | 12 | 1,0 | — |
| Caminar | bucle | 12 | 1,0 (zancada 1,6 tiles por ciclo) | — |
| Correr | bucle | 8 | 0,67 (2,33 tiles por ciclo) | — |
| Caminar sin energía | bucle | 16 | 1,33 (1,28 tiles por ciclo) | — |
| Dormir | bucle | 24 | 2,0 | — |
| Cavar | una vez | 12 | 1,0 | azadón (o pala) |
| Sembrar | una vez | 12 | 1,0 | — |
| Regar | una vez | 14 | 1,17 | regadera |
| Cosechar | una vez | 10 | 0,83 | hoz |
| Recoger | una vez | 10 | 0,83 | cesta |
| Ordeñar | una vez | 14 | 1,17 | cubo |
| Esquilar | una vez | 12 | 1,0 | tijeras |
| Cepillar | una vez | 12 | 1,0 | cepillo |
| Acariciar | una vez | 12 | 1,0 | — |
| Cocinar | una vez | 14 | 1,17 | — |
| Comer | una vez | 12 | 1,0 | — |
| Gesto de hablar | una vez | 10 | 0,83 | — |
| Celebrar | una vez | 14 | 1,17 | — |

En total son 230 fotogramas por dirección.

### 6.2 Nombres (ids en inglés en los datos; textos en las ARB)

| Tipo | id → es / en |
|---|---|
| Siluetas | s1, s2 → «Silueta 1», «Silueta 2» / «Build 1», «Build 2» |
| Tonos | tone-1…6 → «Tono 1…6» / «Tone 1…6» |
| Peinados | short Corto / Short · buzz Rapado / Buzz cut · bob Media melena / Bob · long Melena / Long · ponytail Coleta / Ponytail · bun Moño / Bun · curly Rizado / Curly · braid Trenza / Braid |
| Colores de pelo | black Negro / Black · dark-brown Castaño oscuro / Dark brown · brown Castaño / Brown · red Pelirrojo / Red · blonde Rubio / Blonde · grey Canoso / Grey |
| Conjuntos | workwear Faena / Workwear (peto y camisa) · garden Huerta / Garden · herding Pastoreo / Herding (chaleco de lana) · rain Lluvia / Rain (chubasquero y botas) · winter Invierno / Winter (abrigo y bufanda) · summer Verano / Summer · market Mercado / Market · festive Fiesta / Festive · woodland Bosque / Woodland (chaqueta encerada) · apron Delantal / Apron · overalls Mono / Overalls · knitwear Punto / Knitwear (jersey) |
| Herramientas | hoe Azadón / Hoe · spade Pala / Spade · watering-can Regadera / Watering can · sickle Hoz / Sickle · bucket Cubo / Bucket · shears Tijeras / Shears · brush Cepillo / Brush · basket Cesta / Basket |

El aspecto por defecto es s1, workwear, short, tone-3 y brown.

## 7. Claves ARB (es, en; botones de 14 caracteres como máximo y avisos de 28)
- **Generales:**
  - `playerDebugButton` «Jugador» / «Player»;
  - `playerDebugTitle` «Aspecto del jugador» / «Player look»;
  - `playerTabLook` «Aspecto» / «Look»;
  - `playerTabAnimations` «Animaciones» / «Animations»;
  - `playerTabEnergy` «Energía» / «Energy».
- **Etiquetas:**
  - `playerSilhouetteLabel` «Silueta» / «Build»;
  - `playerSkinToneLabel` «Tono de piel» / «Skin tone»;
  - `playerHairstyleLabel` «Peinado» / «Hairstyle»;
  - `playerHairColorLabel` «Color de pelo» / «Hair colour»;
  - `playerOutfitLabel` «Conjunto» / «Outfit»;
  - `playerToolLabel` «Herramienta» / «Tool»;
  - `playerDirectionLabel` «Dirección» / «Direction».
- **Acciones y avisos:**
  - `playerApply` «Aplicar» / «Apply»;
  - `playerTired` «Sin energía» / «No energy»;
  - `playerLookFailed` «Aspecto no disponible» / «Look not available» (21 y 18 caracteres);
  - `playerCatalogFailed` «Catálogo no válido» / «Invalid catalogue».
- **Con parámetro:** `playerSilhouetteName(number)` y `playerSkinToneName(number)`.
- **Una clave por elemento:** `playerHair*` (8), `playerHairColor*` (6), `playerOutfit*` (12), `playerTool*` (8), `playerAnimation*` (18) y `playerDirection*` (8: S, SO, O, NO, N, NE, E, SE / S, SW, W, NW, N, NE, E, SE).
- **Medición:** `measurePlayerLayered` «Capas» / «Layers» y `measurePlayerTest` «Prueba» / «Test».

En total son unas 75 claves. Requieren `flutter gen-l10n` ([DEV]) y la paridad la comprueba `arb_parity_test`.

## 8. Decisiones (con la alternativa descartada)

| # | Decisión | Descartada y por qué |
|---|---|---|
| D-1 | Hornear las capas de cada clip en un atlas al cargar. Residentes: el movimiento en 8 direcciones. Por demanda: una animación en una dirección. | Cargar las capas sueltas y teñirlas en cada fotograma: ≈ 590 MiB, y 5 dibujos con shader por fotograma. Hornear las 18 animaciones: ≈ 280 MiB. |
| D-2 | Versionar el arte solo tras la aprobación final, con el formato decidido en el piloto. | Versionar cada ronda: ≈ 1,3 GB por exportación en el historial. |
| D-3 | El cuerpo hace de holdout para las demás capas y siempre se dibuja el primero; las demás se ordenan por profundidad exportada por capa y fotograma. | Holdouts cruzados entre ropa y pelo: dejan agujeros con otra combinación. Un orden fijo por fotograma: falla con otros peinados. |
| D-4 | Teñido con `FragmentProgram` al hornear (un dibujo por atlas). | Teñir en Dart píxel a píxel: lento en el móvil. `ColorFilter.matrix`: no hace rampas de 3-5 colores. |
| D-5 | Un generador de Blender por silueta con todas las piezas, y manifiestos generados desde `player_catalog.json`. | 52 manifiestos a mano: se desincronizan del catálogo. |
| D-6 | Índice del arte generado por el CI para RF-3. | Leer los 52 JSON (~29 MB) al arrancar: demasiado lento. |
| D-7 | Juego ↔ casos de uso por `PlayerChannel`, una interfaz del dominio que implementa el actor, como `WorldTimeDebugTarget` en la 009. | Que el Bloc hable con el juego directamente: lógica fuera del dominio y RF-18 sin un caso de uso. |
| D-8 | Matriz dinámica por capa cambiada, con trozos de animaciones de ≤ 60 min. | Exportar todo en cada cambio: 12 h y contrario a RF-11. |
| D-9 | Bloques lisos y contorno «no aplica» en capas sin bloques opacos de 16 px; fotogramas vacíos solo en rasgos, pelo y herramienta. | Aplicar las comprobaciones tal cual: los ojos y la boca fallarían siempre por tamaño. |
| D-10 | Con «sin energía» activo, caminar usa la velocidad de RF-4; correr no cambia. | Bloquear correr: es regla de energía (QUER-48). |
| D-11 | Rampas de colores equiespaciados en luminancia. | Paradas con posición libre: más datos y nada que lo pida aún. |

## 9. Piloto y puerta de decisión
Antes de producir el catálogo se exporta un piloto:
- silueta 1: cuerpo, rasgos, `workwear`, `short` y `hoe`;
- animaciones: reposo, caminar, correr y cavar;
- aspectos de referencia reducidos (en el piloto solo se puede construir el aspecto por defecto; los otros dos se comprueban en la 010d, cuando existan las capas `festive` y `braid`).

Se mide:
- área por fotograma de cada capa y memoria de residentes y pico (RNF-1);
- segundos por render de cada capa con 48 y 24 muestras, con recuadro (RNF-3);
- KB por fotograma en PNG, WebP sin pérdida y WebP con pérdida (D-2);
- RF-15 con el método de holdout;
- tiempo de hornear los residentes en el emulador y en el móvil del usuario (RF-25).

Con esos datos el dueño del producto decide:
- el formato;
- la escala, si no cabe en 64 MB;
- cuánto CI acepta por catálogo.

Nada del catálogo completo se produce antes.

## 10. Estrategia de tests

**Dominio** (Dart puro; cobertura ≥ 80 %, objetivo 95 %):
- `layersFor` en todas las animaciones, con y sin herramienta, y la pala en cavar;
- `rampFor`: cada capa recibe la suya (RNF-5);
- `RampSampler` frente al vector común con Python, y en los extremos 0 y 1;
- `orderFor`: cuerpo primero, profundidad, empates y capas vacías;
- `BakeLayout`: cajas unión, empaquetado sin solapes y pivote;
- `ResidentClips` con tired y sin tired;
- `PlayerAnimationState` con `dt` fijos: fin y vuelta a reposo en la misma dirección, interrupción por movimiento sin herramienta, cambio de animación a mitad (empieza en 0), pausa y `walk-tired`; también a velocidad alta (× 1440 en `dt`).
- Casos de uso con mocktail:
  - `LoadPlayerCatalog`: éxito, error y vacío → Failure;
  - `PlayPlayerAnimation`: sin jugador, herramienta inválida, ticket que se completa;
  - `ChangePlayerLook`: Failure con capa.

**Datos:**
- `PlayerCatalogSource` con `FakeAssetBundle`: válido, ausente, mal formado, recuentos, rampas, herramienta inexistente, duración fuera de rango, índice incompleto y todas las incidencias juntas.
- Archivos reales del disco: `test/design_data/player_catalog_data_test.dart` (catálogo + esquema + índice + cada JSON de capa coherente con el índice) y `controls_rules` con 0,96.

**Juego** (tests-flame):
- `RampTinter` con una imagen gris de 4 × 4 frente a `RampSampler` ± 1. Si `flutter test` no compila shaders en este equipo, se comprueba en el emulador y se anota.
- `PlayerBaker` con atlas PNG de prueba (`test/support/png_atlas.dart`): orden por profundidad en píxeles, una sola imagen y liberación de los grises.
- `PlayerArtCache`: contador de bytes y `dispose`; 3 cambios de aspecto dejan el contador en ± 10 % (RNF-1).
- `PlayerActor`:
  - un fotograma igual para todo (RF-16);
  - posición redondeada (RF-17);
  - cambio de aspecto a mitad sin reiniciar el fotograma;
  - fallo que conserva el aspecto anterior (RF-23);
  - segundo plano que pausa y reanuda.
- `ControlsGame` con `ControlsGameHarness`:
  - jugador por capas con el arte de prueba;
  - «sin energía» que cambia velocidad y animación;
  - canal enganchado y soltado;
  - visor: una vez → reposo; el joystick lo interrumpe.

**Bloc** (bloc_test + mocktail):
- `PlayerDebugBloc`: abrir, borrador, aplicar bien y mal (aviso y registro), animación con `playing` hasta `finished`, interruptor y catálogo fallido.
- `ControlsTestBloc`: carga del jugador y fallo con capa (RF-22).
- `MeasurementBloc`: chip de jugador.

**Widgets:**
- la hoja muestra los 5 selectores con muestras, las 18 animaciones y el aviso;
- el botón solo en dev (RF-28);
- textos en las dos lenguas (RF-29).

**Herramienta** (pytest; cobertura 100 %):
- manifiesto nuevo, grupos por clip, `depth` y vacíos;
- `ramp` frente al vector;
- `layers` (RF-9), con cada incoherencia por separado;
- `compose` y `reference` con imágenes sintéticas (pasa, media, 1 %);
- `player_index`;
- `player_plan` (diff → capas, común → todas, trozos ≤ 60 min);
- `player_merge`;
- láminas con dimensiones y celdas;
- `player_layer_checks` (altura, zancada de walk-tired).
- `FakeRenderer` y `PaintedRenderer` ganan capas, holdout simulado y profundidad.

**CI y manual:**
- el workflow del piloto y del catálogo con las comprobaciones bloqueantes en verde;
- RF-25 y RNF-2 en el móvil del usuario (profile, pasadas alternas y cámara fija);
- RNF-1 con el contador;
- revisión de arte en un máximo de 3 rondas (RNF-6);
- emulador en horizontal (sabor dev) y APK prod (sin selector ni `assets/sprites`, con `assets/player`).

## 11. Cobertura de los RF

| RF | Dónde |
|---|---|
| RF-1, RF-2 | `player_catalog.json`, `PlayerCatalog`, `PlayerCatalogSource` |
| RF-3 | `PlayerCatalogSource`, índice (D-6), `MapErrorView` |
| RF-4 | `controls_rules.json`, `ControlsRules`, `ControlsGame` (D-10) |
| RF-5, RF-6 | `models/player`, manifiestos de capa, `materials.py` |
| RF-7 | `player_layer_checks` (altura bloquea, 7 cabezas informa) |
| RF-8 | `quality.py` y `vertical.py` por capa (D-9) |
| RF-9 | `layers.py`, `player_review.py` |
| RF-10 | manifiestos con `shadow: false`; `GroundShadowComponent` en `PlayerActor` |
| RF-11 | `player_plan.py`, `player_review.py` (D-8) |
| RF-12 | `player_sheets.py` |
| RF-13 | holdout del cuerpo + `depth` + `LayerOrder` + `PlayerBaker` (D-3) |
| RF-14 | `TintResolver`, `RampSampler`, `player_ramp.frag`, `RampTinter` |
| RF-15 | `reference.py`, `compose.py`, trabajo `reference` |
| RF-16, RF-17 | horneado: una imagen por fotograma, una posición redondeada; luz de la 009 encima |
| RF-18 | `PlayPlayerAnimation`, `PlayerChannel` |
| RF-19, RF-20 | `PlayerAnimationState`, `gait.py`, `player_layer_checks` |
| RF-21 | `LoadPlayerLookArt`, `ResidentClips`, `ControlsTestBloc` (cambio de spec D-1) |
| RF-22 | `PlayerArtFailure(capa)`, `ControlsTestBloc.Failed`, `MapErrorView` |
| RF-23 | `PlayerActor.changeLook`, `PlayerDebugBloc`, `playerLookFailed`, `AppLogger` |
| RF-24, RF-26 | `PlayerDebugSheet`, `PlayerDebugBloc`, `PlayerAnimationState` |
| RF-25 | horneado de residentes; medición en el móvil |
| RF-27 | sin Drift; el aspecto por defecto en cada apertura |
| RF-28 | `register_debug_tools`, pubspec (`assets/player` en los dos sabores), comprobación de prod |
| RF-29 | ARB (apartado 7), `PlayerTexts` |
| RNF-1 | D-1, `PlayerArtCache`, contador en `SceneStats` |
| RNF-2 | chip de jugador en la medición; jugador de prueba en dev |
| RNF-3 | matrices y trozos ≤ 60 min, informe del piloto |
| RNF-4 | determinismo de la 006 (semilla, mismo orden) |
| RNF-5 | tests de dominio con `dt` y rampas |
| RNF-6 | láminas, GIF y mapa grande |
| RNF-7 | sin dependencias: el shader es un asset de Flutter y WebP lo decodifica el motor |

## 12. División propuesta
La spec es demasiado grande para unas 10 tareas.
- **010a: catálogo, dominio y datos (Dart).** JSON, esquema, entidades, servicios, casos de uso, índice, `controls_rules` ([DEV] build_runner) y `SpriteFrame` con `depth` y `empty`.
- **010b: herramienta por capas y piloto (Python, Blender y CI).** Manifiesto, grupos, holdout, profundidad, coherencia, composición, referencia, rampa, láminas, plan, merge y workflow. Incluye el piloto y su informe, que llevan a la **puerta de decisión**.
- **010d: la herramienta lista para el catálogo.** Render por recuadro, WebP sin pérdida en la unión de capas, la sincronización y el lector del juego, plan de trozos con los tiempos medidos y nueva medición con el piloto. Sin arte nuevo.
- **010e: cuerpo, rasgos y animaciones.** Silueta 2 y las 18 animaciones en las 2 siluetas; rondas de revisión de arte. **Hecha (16 dic 2026; specs/010e-jugador-cuerpo/mediciones.md):** silueta 2 más esbelta; 13 gestos en `poses.py`; cuerpo y rasgos de las 2 siluetas con las 18 animaciones ≈ 47,6 MiB de WebP, ≈ 55 min de reloj y ≈ 2 h 43 min de ejecutor (≈ 1,2 s por render con el recuadro, no los 3 s del plan: el margen queda para ropa y pelo, que son más pesados); aprobada a la 1.ª ronda (quedan 2 de 3 para 010f y 010g). Un gesto de una vez dura `segundos × 24` fotogramas de origen (antes se pedía uno más: el índice avisaba de un fotograma de más).
- **010f: los 12 conjuntos.** Rondas de revisión de arte. **Hecha (25 dic 2026; specs/010f-jugador-conjuntos/mediciones.md):** 12 conjuntos × 2 siluetas = 24 capas de ropa, cada uno un módulo de Python puro (`models/player/outfits/`), con las 18 animaciones; ≈ 2,1 s por render y ≈ 26 h de ejecutor para el catálogo de ropa; aprobada a la 2.ª ronda de arte (queda 1 de 3 para la 010g; el brazo despegado del hombro con la mano alta se mira en la 010g si hace falta). Límites decididos por el dueño del producto: contorno oscuro de capa 0,17, RF-15 ≤ 1,25 % de píxeles a más de 24/255 y excepción de RNF-3 para `merge` (límite 240 min) y `review` (90 min). El plan del CI compara con el último commit que pasó y exporta también cuerpo y rasgos de la silueta de lo que cambia.
- **010g: los 8 peinados y las 8 herramientas, rampas y cierre del catálogo.** Los 2 aspectos de referencia que faltan (RF-15), mediciones finales de tamaño y tiempo (RNF-3), versionado del arte en `assets/player` (con la entrada en `pubspec.yaml` y la comprobación de prod en `ci.yml`) y aprobación final de arte (RNF-6, máximo 3 rondas entre 010e, 010f y 010g). **Hecha (28 dic 2026; specs/010g-jugador-peinados-herramientas/mediciones.md):** 8 peinados (semillas 1301-1316) y 8 herramientas como módulos de datos puros; 52 capas, 18 animaciones, 8 direcciones, 6.366 atlas = 703 MB de WebP sin pérdida (ropa 518, pelo 99, cuerpos 48); índice del arte completo y sin avisos; exportación de 166 trabajos = 48 h de ejecutor, ningún trabajo de render sobre 39 min; `merge` 86 min en el CI (360 de límite) y `review` 9 min en local (150). Aprobada a la 3.ª ronda de arte (3 de 3). Límites decididos por el dueño del producto: contorno oscuro de capa 0,18; RF-15 con pelo ≤ 3,6/255 y 2,3 % (≤ 5,5/255 y 5,3 % con pelo largo o trenza). El arte NO se versiona (repo público, ≈ 0,7 GB): en Git solo el índice y la procedencia; el APK de prod con el arte pesa 727 MB y necesita paquetes de activos. La 010c (juego) es lo siguiente.
- **010c: juego y herramientas dev.** Shader (pubspec), tinter, horneado, caché, `PlayerActor`, canal, cambios en `ControlsGame`, Bloc y hoja, ARB ([DEV] gen-l10n), chip de medición y comprobación de prod. Se hace **con el arte final** y mide RF-25, RNF-1 y RNF-2 (mediciones finales del juego); la validación del catálogo (RF-3) es estricta, sin modo piloto.

**Cambio de orden (15 dic 2026, decisión del dueño del producto):** la 010c ya no se hace con el arte del piloto. Se produce primero el catálogo completo y después se integra en el juego. Motivo: con el arte del piloto el catálogo sería inválido (RF-3 exige todo el arte) y habría que versionar arte provisional o abrir una excepción en la validación.

Orden: 010a → 010b (piloto) → puerta → 010d → 010e → 010f → 010g → 010c.
