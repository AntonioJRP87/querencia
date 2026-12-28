# Querencia · exportación de sprites (escena plantilla y pipeline)

Herramienta del equipo de arte: renderiza en Blender las 8 (o 4) direcciones de cada animación de un modelo, recorta los fotogramas, los empaqueta en atlas y escribe un JSON con su descripción. No toca la app (`lib/`). Spec: `specs/006-exportacion-sprites/` (QUER-32; documentación en QUER-149).

Nadie del equipo necesita Blender en local: la exportación oficial se ejecuta en el CI, en Linux, con Blender 5.3.0 sin pantalla (ver «Cómo se ejecuta en el CI»).

## Escena plantilla

Software: Blender 5.3 (bpy 5.3, Cycles CPU). El `.blend` se abre en Blender 5.x. `python3 querencia_render.py setup` genera `escena_plantilla.blend` limpia; `python3 querencia_render.py test` regenera las pruebas de `out/` y guarda `escena_pruebas.blend` (con un tile y un cubo de ejemplo). Requisitos de esos dos comandos: Python 3.13 y `pip install bpy`.

| Parámetro | Valor |
|---|---|
| Cámara | Ortográfica, fija: elevación 30°, giro 45°, sin rotación entre modelos |
| Escala | 1 unidad = 1 tile (arista 1 m). Rombo de 128×64 px lógicos, renderizado al doble: 256×128 px |
| Lienzo del sprite | 512×512 px, ortho_scale 2,828; el centro de la base del objeto cae en el centro del lienzo (ver «Pivote») |
| Luz | Mundo gris neutro 0,62 + sol blanco (sin tinte); la hora y la estación se aplican en juego |
| Dirección de la luz | Desde arriba a la izquierda de la pantalla; la sombra cae hacia abajo a la derecha |
| Sombra | Segunda pasada: RGB negro y solo alfa; el objeto proyecta pero no se ve |
| Color | Vista «Estándar», sin tonemapping |

Medido en las pruebas: tile 254×128 px (umbral alfa 50 %, 256×128 con los vértices antialiasados); cubo de 1 tile: 256 px de ancho y 285 px de alto (128 de rombo + 157 de altura).

## Qué hace la exportación

Por cada modelo y cada animación del manifiesto:

1. Valida el manifiesto, el archivo del artista y la escena (todos los errores a la vez) y no escribe nada si hay alguno.
2. Renderiza cada fotograma a 12 fps en cada dirección, girando solo el modelo; la cámara, la luz y la escala son las de la plantilla. Dos pasadas por fotograma: `body` (el modelo sin suelo) y `shadow` (solo la sombra).
3. Recorta cada pasada a su rectángulo pintado y guarda el desplazamiento.
4. Empaqueta los fotogramas en atlas de como máximo 2048 × 2048 px y escribe un JSON por modelo.
5. Confirma la salida de forma atómica: la carpeta anterior del modelo no se toca hasta el final.

El `.blend` del artista nunca se modifica ni se guarda (se comprueba con su SHA-256 antes y después).

## Contrato del artista

Lo que debe cumplir cada modelo para exportarse:

- **Escala**: 1 unidad de Blender = 1 tile (arista 1 m). Z hacia arriba.
- **Origen**: el origen del modelo está en el centro de su base. La caja envolvente del modelo en reposo (todas las mallas, con el armazón en pose de reposo) está centrada en X e Y y apoya en Z = 0, con una tolerancia de 0,01 tiles.
- **Frente**: el eje al que mira el frente del modelo en reposo se declara en el manifiesto con `front`. Valores admitidos: `+X`, `-X`, `+Y` y `-Y`; por defecto `-Y`. La dirección `s` es la que mira a la cámara.
- **Animaciones en el sitio**: cada animación se mantiene en el sitio. Durante el rango exportado, el origen de los objetos de primer nivel y la cabeza de los huesos raíz no se desplazan más de 0,01 tiles respecto al primer fotograma.
- **Acciones**: cada animación del manifiesto nombra una acción del archivo y un rango de fotogramas (inicial ≤ final). Las animaciones que se repiten llevan `loop: true`; el último fotograma exportado no repite el primero.
- **Cámaras y luces del modelo**: se ignoran (con un aviso) y se usan solo las de la plantilla.
- **Encuadre**: el cuerpo no puede salirse del lienzo (si toca el borde, la exportación aborta con el nombre del fotograma) y no puede quedar vacío. Si la sombra toca el borde solo hay un aviso; una sombra vacía se permite y queda marcada en el JSON.
- **Tamaño de los fotogramas**: un fotograma recortado, con su margen, tiene que caber en un atlas de 2048 × 2048 px.

## Manifiesto del modelo

Un JSON por modelo en `models/<modelo>.json`. Ejemplo real (`models/test-quadruped.json`):

```json
{
  "model": "test-quadruped",
  "type": "farm_animal",
  "blend": "../test_assets/test-quadruped.blend",
  "source": { "collection": "Quadruped" },
  "armature": "QuadrupedRig",
  "front": "-Y",
  "directions": 8,
  "canvas": 512,
  "shadow": true,
  "animations": [
    { "name": "idle", "action": "idle", "start": 1, "end": 2, "loop": true },
    { "name": "walk", "action": "walk", "start": 1, "end": 4, "loop": true }
  ]
}
```

| Campo | Obligatorio | Significado |
|---|---|---|
| `model` | sí | Identificador del modelo |
| `type` | sí | Tipo de modelo: `player`, `dog`, `farm_animal`, `neighbor` o `wildlife` |
| `blend` | sí | Ruta del `.blend`, relativa al manifiesto |
| `source` | sí | `{"collection": "<nombre>"}` o `{"object": "<nombre>"}` |
| `armature` | no | Objeto animado; por defecto el único armazón del modelo |
| `front` | no | Eje del frente: `+X`, `-X`, `+Y` o `-Y` (por defecto `-Y`) |
| `directions` | sí | 8 o 4, el que fija la tabla de la configuración para el tipo |
| `canvas` | no | Lienzo en px: 512 (por defecto) o 1024 |
| `shadow` | no | Si se exporta la pasada de sombra (por defecto `true`) |
| `animations` | sí | Lista de `{name, action, start, end, loop}` (`loop` por defecto `false`) |

Un campo desconocido es un error. El `.blend` generado del modelo de prueba (`test_assets/test-quadruped.blend`) no se versiona: lo genera `test_assets/make_test_quadruped.py` con Blender.

## Configuración

Las cifras del pipeline están en `export_config.json`, no en el código:

| Cifra | Valor |
|---|---|
| Fotogramas por segundo de salida | 12 fps |
| Tamaño máximo de un atlas | 2048 × 2048 px |
| Margen alrededor de cada fotograma | 2 px |
| Máximo de atlas por pasada | 99 |
| Máximo de fotogramas por dirección | 999 |
| Longitud máxima de un identificador | 48 |
| Lienzos permitidos | 512 (por defecto) y 1024 |
| Tolerancia del origen y de «en el sitio» | 0,01 tiles |
| Muestras de Cycles | 48 (cuerpo), 128 (sombra); semilla 0 |
| Ruido del render | Eliminación de ruido con OpenImageDenoise activada; límite de 10 a los fireflies (muestras indirectas muy brillantes; 0 = sin límite) |
| Umbral de ruido de la sombra | alfa menor de 0,03 pasa a 0 |
| Umbral de ruido del cuerpo | alfa menor de 0,05 pasa a 0 |
| Margen del recuadro de render | 64 px (`render.box_margin_px`) |

Direcciones por tipo de modelo:

| Tipo | Direcciones |
|---|---|
| `player` | 8 |
| `dog` | 8 |
| `farm_animal` | 8 |
| `neighbor` | 8 |
| `wildlife` | 4 |

## Convención de nombres

Identificadores (modelo, animación): solo `a-z`, `0-9` y `-`, hasta 48 caracteres. El separador entre partes es `_`.

| Qué | Nombre |
|---|---|
| Fotograma | `<modelo>_<animacion>_<direccion>_<NNN>` (NNN de 000 a 999) |
| Atlas | `<modelo>_<pasada>_<NN>` (NN de 00 a 99; pasada `body` o `shadow`) |
| Imagen de un atlas | `<modelo>_<pasada>_<NN>.png` |
| JSON del modelo | `<modelo>.json` |
| Render sin recortar | `<fotograma>_<pasada>.png` |

Ejemplo: `test-quadruped_walk_sw_001` está en el atlas `test-quadruped_body_00`.

## Direcciones

8 direcciones (`s`, `sw`, `w`, `nw`, `n`, `ne`, `e`, `se`) o 4 (`sw`, `nw`, `ne`, `se`). Cada dirección es una dirección de pantalla; la tabla da el ángulo de mundo al que mira el frente (en grados, contra el reloj alrededor de +Z, desde +X):

| Dirección | Ángulo de mundo |
|---|---|
| `s` | -45° |
| `sw` | -90° |
| `w` | -135° |
| `nw` | 180° |
| `n` | 135° |
| `ne` | 90° |
| `e` | 45° |
| `se` | 0° |

El giro de cada dirección es el ángulo de la tabla menos el del frente declarado (`front`); se aplica a un vacío padre en el origen del mundo y el modelo no se toca. La cámara de la plantilla mira hacia −X, +Y, así que «hacia la cámara» (`s`) es la dirección de mundo (+1, −1).

## Fotogramas

La duración de una animación es `(end − start + 1) / fps del archivo del artista`. El número de fotogramas de salida es esa duración por 12 fps, redondeado al más cercano (los empates hacia arriba) y como mínimo 1. Con bucle se toman `start + i · fps_origen / 12`, sin llegar nunca al fotograma que repetiría el primero; sin bucle los instantes se reparten de `start` a `end`, y el último fotograma es siempre `end`. Con un origen de menos de 12 fps se repiten fotogramas. Un máximo de 999 fotogramas por dirección.

## Recorte, margen y atlas

- Cada pasada se recorta al rectángulo con alfa > 0 y se guarda su desplazamiento (cuerpo y sombra por separado).
- El alfa del cuerpo sale sin ruido: el alfa menor de 0,05 (el filtro de ruido del render deja alfa de 1 a 12 repartido por el lienzo) pasa a 0 antes de recortar; el color del resto no se toca.
- La sombra sale limpia: RGB negro y solo alfa; el alfa menor de 0,03 es ruido y pasa a 0.
- Empaquetado MaxRects sin rotar, con varias estrategias; se elige la que da menos atlas y, a igual número, menor área. Cada atlas mide lo justo, redondeado a múltiplo de 4 y de 2048 × 2048 px como máximo.
- Cada fotograma lleva un margen de 2 px alrededor, hecho repitiendo sus píxeles de borde, para que el filtrado bilineal no mezcle fotogramas vecinos.
- PNG RGBA de 8 bits con alfa recto (no premultiplicado).

## Pivote

El pivote es la proyección del origen del modelo con la cámara fija: el centro del lienzo (256, 256 con un lienzo de 512; es el «píxel (255,5)» en índices de píxel). Se guarda en coordenadas de borde de píxel, con decimales y origen arriba a la izquierda, de dos formas: `pivot_canvas` (en el lienzo) y `pivot_trimmed` (en el fotograma recortado, `pivot_canvas` menos el desplazamiento). Con un lienzo de 1024 la cámara aumenta su `ortho_scale` y los px por tile no cambian: el mismo fotograma mide lo mismo y su pivote es el centro (512, 512).

## Formato del JSON

Un JSON por modelo, versión `"1"`, con las claves en este orden. Extracto real de la exportación del modelo de prueba:

```json
{
  "format": "1",
  "unit": "px",
  "fps": 12,
  "model": "test-quadruped",
  "type": "farm_animal",
  "canvas": { "width": 512, "height": 512 },
  "directions": ["s", "sw", "w", "nw", "n", "ne", "e", "se"],
  "passes": {
    "body": { "atlases": [ { "name": "test-quadruped_body_00", "file": "test-quadruped_body_00.png", "width": 2044, "height": 732 } ] },
    "shadow": { "atlases": [ "..." ] }
  },
  "animations": [
    {
      "name": "walk",
      "loop": true,
      "frames": 2,
      "directions": {
        "sw": [
          {
            "name": "test-quadruped_walk_sw_000",
            "index": 0,
            "body": {
              "atlas": "test-quadruped_body_00",
              "rect": { "x": 214, "y": 505, "w": 208, "h": 169 },
              "offset": { "x": 148, "y": 118 },
              "pivot_canvas": { "x": 256.0, "y": 256.0 },
              "pivot_trimmed": { "x": 108.0, "y": 138.0 }
            },
            "shadow": { "empty": false, "atlas": "...", "rect": {}, "offset": {}, "pivot_canvas": {}, "pivot_trimmed": {} }
          }
        ]
      }
    }
  ]
}
```

`rect` es la posición del fotograma en su atlas; `offset`, la esquina superior izquierda del fotograma recortado en el lienzo. Una sombra vacía es `{"empty": true}`. Con `shadow: false` no hay pasada `shadow` ni entradas de sombra. Dos exportaciones del mismo modelo en la misma máquina y con el mismo Blender dan el mismo JSON.

## Carpeta de salida

- Por defecto, `build/sprites/<modelo>/` (ignorada por git); `--out` indica otra carpeta, que es la carpeta propia del modelo y puede contener archivos ajenos.
- Se escribe todo en una carpeta temporal (`.querencia_tmp`) y solo al terminar se mueve a su sitio; si la exportación falla o se interrumpe, la salida anterior queda intacta.
- La herramienta anota lo que escribe en `.querencia_export` y, en la siguiente exportación, sustituye solo eso; los archivos ajenos no se tocan, y uno ajeno con el nombre de un archivo nuevo es un error.
- Un bloqueo (`.querencia_export.lock`, con el pid y el equipo) impide dos exportaciones a la vez; si quedó obsoleto, el mensaje explica cómo borrarlo.
- Un apagón durante la confirmación final (milisegundos) lo repara solo la siguiente ejecución antes de hacer nada más.
- `--keep-raw <carpeta>` guarda además los renders sin recortar (cuerpo y sombra, con el tamaño del lienzo), para revisarlos o para verificar la exportación:

```
python3 -m sprite_export.verify <carpeta de salida> <carpeta de renders>
```

`verify` reconstruye cada fotograma desde los atlas y el JSON y lo compara con su render (el color solo donde el alfa no es 0).

## Códigos de salida

| Código | Significado |
|---|---|
| 0 | Exportación terminada |
| 1 | Validación: manifiesto, archivo del modelo o escena incorrectos (no se escribe nada) |
| 2 | Render o empaquetado (cuerpo vacío o cortado, fotograma que no cabe, más de 99 atlas, interrupción); la salida anterior no se toca |
| 3 | Carpeta de salida bloqueada por otra exportación |
| 4 | Uso incorrecto de la línea de órdenes o configuración dañada |

Los mensajes están en español y nombran el modelo, la animación, el fotograma o el campo y qué hacer.

## Cómo se ejecuta en el CI

La exportación oficial corre en el workflow `.github/workflows/sprites-export.yml` (trabajo `sprites-export`), solo con cambios en `tools/blender/**` y a mano; no es requisito del check de Flutter. Usa Blender 5.3.0 (descargado de download.blender.org con su SHA-256 fijado y guardado en caché) con el Python 3.13 y el numpy 2.3.4 que trae. Pasos: genera el modelo de prueba, pasa las comprobaciones de escena, exporta el modelo de prueba y pasa las comprobaciones de la exportación. Los comandos son estos:

```
blender -b --factory-startup --python-exit-code 1 --python test_assets/make_test_quadruped.py
blender -b escena_plantilla.blend --python-exit-code 1 --python ci/scene_checks.py
blender -b escena_plantilla.blend --python export_sprites.py -- --manifest models/test-quadruped.json --out <salida> --keep-raw <renders>
python ci/export_checks.py --blender <ruta de blender> --out <salida> --raw <renders>
```

`--python-exit-code 1` hace que un error de Python dentro de Blender termine el proceso con código distinto de 0. Todo lo que va tras `--` lo recibe la herramienta; lo anterior es de Blender.

Para ver el resultado: en GitHub, Actions → «Sprites export» → la ejecución. El resumen del trabajo lista cada comprobación («CHECK <nombre>: OK»). Los artefactos, que se conservan 7 días:

| Artefacto | Contenido |
|---|---|
| `sprites-export-output` | Atlas PNG y JSON del modelo exportado |
| `sprites-export-raw` | Renders sin recortar (`--keep-raw`) |
| `sprites-export-logs` | Logs de cada paso y el `.blend` del modelo de prueba |

Se descargan desde la propia página de la ejecución o con `gh run download <id> -n sprites-export-output`. (Las carpetas ocultas no se suben: el registro `.querencia_export` no va en el artefacto.) Un workflow solo se puede lanzar a mano desde la rama por defecto; una rama se prueba con su PR.

## El jugador por capas (spec 010)

El jugador no se exporta como un modelo, sino como **52 capas** que el juego dibuja una sobre otra (`assets/data/player_catalog.json` es la única fuente de ids, duraciones y herramientas):

| Tipo | Capas | Se tiñe | Notas |
|---|---|---|---|
| `body` | 2 (una por silueta, `s1` y `s2`) | con el tono de piel | siempre se dibuja la primera |
| `features` | 2 | no | ojos y boca |
| `outfit` | 12 × 2 siluetas | no | |
| `hair` | 8 × 2 siluetas | con el color de pelo | con las cejas |
| `tool` | 8 | no | la misma para las dos siluetas; solo tiene las animaciones que la usan |

Contrato de cada capa (lo escribe `ci/player_manifest.py`; la escena de Blender lo sigue):

- el modelo se llama `player-<tipo>[-<variante>][-<silueta>]` (por ejemplo `player-outfit-garden-s2`) y es una colección (`Body`, `Features`, `Outfit_<id>`, `Hair_<id>`, `Tool_<id>`) del `.blend` de su silueta (`generated/player-s1.blend`; la herramienta va en el de `s1`), con el armazón común `PlayerRig`;
- lienzo de 1024 px, 8 direcciones, 12 fps, **sin sombra** y con `depth`: cada fotograma anota su distancia a la cámara, en tiles, y el juego ordena las capas con ella;
- las capas que no son el cuerpo tienen como `holdout` la colección `Body`: lo que el cuerpo tapa no está en la capa. El cuerpo, el teñido y el pelo se exportan en grises;
- los atlas van por clip (`atlas_group: clip`: `<modelo>_<animación>_<dirección>_body_NN`);
- un fotograma puede estar vacío (`"body": {"empty": true}`) solo en `features`, `hair` y `tool`;
- a 24 fps de origen, toda animación va de `1` a `segundos × 24`; en una de una vez el último fotograma es su última pose (reposo) y el exportador reparte los fotogramas del primero al último, así que el juego recibe `segundos × 12`, como dice el catálogo.

Scripts (Python normal, sin Blender; `python <script> -h` explica sus opciones):

| Script | Qué hace |
|---|---|
| `ci/player_plan.py` | de los archivos cambiados saca las capas y las reparte en trozos de animaciones de unos 50 min de render (bloque `player_plan` de `export_config.json`); escribe una matriz por tipo. `--layers` y `--animations` filtran. |
| `ci/player_manifest.py` | escribe el manifiesto de una capa y un trozo. |
| `ci/player_merge.py` | une los trozos de cada capa en `<modelo>.json` y sus atlas, todo en una carpeta (el formato de `assets/player`); falla si falta un trozo o se repite una animación. |
| `ci/player_review.py` | coherencia entre capas (RF-9), composición contra el render de referencia (RF-15: diferencia media ≤ 2/255 y ≤ 1,25 % de píxeles a más de 24/255); con cualquier peinado, límites propios de ≤ 3,6/255 y ≤ 2,3 % (`quality.reference_hair_*`: el pelo son miles de hebras con quitaruido y no da el mismo ruido solo que junto al cuerpo; en los píxeles de pelo la diferencia media es de 9/255 y en la ropa de 0,6), y con pelo largo o trenza ≤ 5,5/255 y ≤ 5,3 % (`quality.reference_loose_hair_*`: además se mete en el volumen de la ropa gruesa y la capa solo recorta el cuerpo, así que el cuello de la ropa no lo tapa); medidos con las 18 animaciones y un 20 % de margen (010g, T7) de las muestras (aspecto por defecto, dos sorteados y una por conjunto y silueta) que usan alguna capa cambiada, láminas y GIF (RF-12), índice del arte y `summary.md`. Imprime `CHECK <nombre>: OK\|FAIL <valor> / <límite>` y sale con 1 si algo falla, pero lo deja todo escrito. |
| `sprite_export/player_index.py` | `python -m sprite_export.player_index --exports … --catalog … --out …` escribe `player_art_index.json` y dice qué falta. |

Las muestras de referencia son el aspecto por defecto y dos más sorteados con una semilla fija (`python ci/player_review.py --catalog assets/data/player_catalog.json --print-samples`); el trabajo que las renderiza deja cada una en `reference-<n>/`. El color de piel y de pelo no cuentan: la comparación es neutra, en grises. Además hay una muestra por conjunto y silueta (`reference-outfit-<conjunto>-<silueta>`: cuerpo, rasgos y ese conjunto, sin pelo ni herramienta) que se mide en `idle`, `walk`, `sleep` y `celebrate`, direcciones `s` y `ne`; solo se renderiza y mide si se exportan sus capas, y no deja nota si no es el caso.

### Las dos siluetas y las 18 animaciones (spec 010e)

- **Silueta 2** (`generated/player-s2.blend`): más esbelta que la 1 (torso, cadera, brazos y piernas más estrechos; extremidades ≈ 15 % más finas) con la misma altura (2 tiles), la misma cabeza, la misma longitud de piernas y los mismos colores. `models/player/layout.py` guarda los anchos por silueta (`SILHOUETTES`, `body_of`, `blend_name`). Lleva cuerpo, rasgos y los 12 conjuntos (010f) en las dos siluetas; el pelo (010g) se construirá sobre cada silueta y la herramienta sobre la primera.
- **Los 5 movimientos** (`idle`, `walk`, `run`, `walk-tired`, `dig`) salen de `models/player/gait.py` y los **13 gestos** (`sleep`, `sow`, `water`, `harvest`, `gather`, `milk`, `shear`, `brush`, `pet`, `cook`, `eat`, `talk`, `celebrate`) de `models/player/poses.py`: tablas de poses clave en números puros que `animations/` convierte en acciones de `PlayerRig`. Todas las acciones llevan claves en todos los huesos. Las piernas son rígidas: los gestos bajos inclinan el tronco y bajan el cuerpo (≤ 0,12 tiles) en vez de agacharse. `sleep` tumba la raíz (boca arriba) y `celebrate` salta con el cuerpo y las piernas; ninguna animación desplaza la raíz (solo `sleep` la gira y la sube, para apoyar el cuerpo en el suelo).
- **Agarre de la herramienta:** los 6 gestos con herramienta (`water`, `harvest`, `gather`, `milk`, `shear`, `brush`; `dig` va aparte) llevan la mano derecha en `GRIP` en su segunda clave; la herramienta se pegará a `hand_r` en la 010g.
- **Comprobaciones nuevas de `ci/player_checks.py`** (`--silhouette s1|s2`, el job `scene` recorre las dos): las 18 acciones existen, duración y cierre de cada una, ningún hueso baja más de 0,02 tiles bajo el suelo (salvo `sleep`), `sleep_on_its_back` y `sleep_above_ground` (tumbado, la raíz sube lo que dice `LYING_LIFT` y ningún miembro baja del suelo).
- **Exportación por defecto del workflow** (`DEFAULT_LAYERS` y `DEFAULT_ANIMATIONS` en `sprites-export-player.yml`, que `models/player/layers.py` repite y un test vigila): `body-s1`, `body-s2`, `features-s1` y `features-s2` con las 18 animaciones (spec 010e; 8 trabajos de unos 40 min en el peor caso). Desde la spec 010f (T8) se exportan además los 12 conjuntos en las dos siluetas (`outfit-*-s1` y `outfit-*-s2`, 24 capas) con las 18 animaciones (`all`), más las referencias de cada conjunto. El filtro irá creciendo con 010f y 010g.
- **Láminas de revisión** (`sprite_export/player_sheets.py`): además de las de cada capa, `animations_<silueta>_sheet.png` (cada animación en 6 poses de frente y de lado), `silhouettes_sheet.png` (las dos siluetas lado a lado) y un GIF por animación y dirección (`s`, `ne`) de cada silueta (`player_default_…` la silueta por defecto, `player_s2_…` la otra). En `sleep` la ventana de la celda se centra en el cuerpo, porque tumbado es más ancho que la celda (solo en las láminas).

### Los 12 conjuntos de ropa (spec 010f)

Cada conjunto es un módulo de Python puro en `models/player/outfits/<id>.py` (`ID`, los colores, `ALT` y `make(cloth)`); `outfits/pieces.py` tiene las prendas (camisa, pantalón, pantalón corto, botas, zapatos, sandalias, peto, delantal, abrigo, capucha, bufanda, bolsillos, jersey, chaleco, chaqueta) y `outfits/cloth.py` el cálculo sobre el cuerpo. `outfits/scene.py` es lo único que importa `bpy`. Una prenda se escribe sobre una pieza del cuerpo (`cloth.over`, `cloth.section`, `cloth.custom`) y se reparte por hueso (`arm_l`, `leg_r`, `body`, `head`…): una prenda larga se parte en una pieza por hueso (abrigo: tronco, caderas, mangas y una falda por pierna) para que se mueva con el miembro.

**Cómo se añade un conjunto:**
1. Crear `models/player/outfits/<id>.py` con los colores (valores lineales, nunca negro ni blanco puros) y `ALT` con el tono oscuro de cada color; `cloth.with_gap` lo separa al menos 22 niveles de luminancia (si no, el quitaruido deja bloques lisos).
2. Registrarlo en `OUTFIT_MODULES` de `layout.py` en el orden del catálogo y en `assets/data/player_catalog.json`.
3. `pytest` (los tests de `test_player_outfits*.py` recorren todos los conjuntos y las dos siluetas: nombres únicos, cobertura, altura, suelo, que ninguna pieza toque la caja de los rasgos, el volumen a ≤ 0,2 tiles del cuerpo y las piezas de pierna sin cruzar la línea media).
4. El CI exporta las capas `outfit-<id>-s1` y `outfit-<id>-s2` (el plan añade también el cuerpo y los rasgos de la silueta) y mide el recuadro, la coherencia entre capas y la referencia `reference-outfit-<id>-<silueta>`.

**Reglas aprendidas con el arte:** los colores muy oscuros dan píxeles puros y contorno oscuro (aclarar el color antes de tocar un límite); una pieza que llega al extremo de un miembro lo pasa `END_OVERSHOOT` (0,004 tiles), porque una tapa en el mismo plano que la del cuerpo parpadea en negro; los nombres de objeto de Blender son globales (cada pieza lleva el prefijo `<id>_`).

**Coste medido** (`specs/010f-jugador-conjuntos/mediciones.md`): ≈ 2,1 s por render de ropa con el recuadro (0,9-2,7 s según el ejecutor); una capa son 1.840 renders (≈ 65 min, 2 trabajos); 24 capas ≈ 26 h de ejecutor y ≈ 4-5 h de reloj; el `merge` de las 28 capas pasa de 60 minutos (excepción de RNF-3, límite 240 en la 010f y 360 desde la 010g; el `review`, que compone y mide todas las capas, tenía 90 y tiene 150) porque comprime los atlas a WebP. Cada capa de ropa ocupa 15-20 MB de WebP. Para el catálogo completo (010g, T7) el plan cuenta 4 s por render (`player_plan.seconds_per_render`; en ejecutores lentos se han medido hasta 4,5 s) para que ningún trozo pase de ≈ 52 min planificados y quepa en los 60 del trabajo; el `merge` codifica los atlas a WebP en paralelo (un proceso por núcleo, `--workers`; el resultado es idéntico byte a byte) y tiene 360 min, y el `review` 150, como margen de seguridad con las 52 capas.

### Los 8 peinados y las 8 herramientas (spec 010g)

**Peinados.** Cada uno es un módulo de datos puros en `models/player/hair/<id>.py` (`make(cloth)` devuelve un `Hair`: colección, piezas, el hueso al que sigue cada pieza, las hebras con su semilla y, si hace falta, grosor, agrupación y rizo en `Hair.strand`); `hair/hairstyle.py` define `Hair`, `HAIR_LIGHT` y `HAIR_DARK` (el pelo se exporta en grises y el juego lo tiñe con la rampa) y `hair/scene.py` es lo único que importa `bpy`. Las hebras son partículas `HAIR` (`common/fur.py`); la semilla es fija (1301-1316) para que el resultado sea idéntico entre ejecuciones.

**Cómo se añade un peinado:**
1. Crear `models/player/hair/<id>.py` con una semilla nueva y piezas que sigan `head` (o `body` si cuelgan por la espalda).
2. Registrarlo en `HAIR_MODULES` de `layout.py` en el orden del catálogo y en `assets/data/player_catalog.json`.
3. `pytest` (los tests de `test_player_hair*.py` recorren todos los peinados y las dos siluetas) y, en el CI, el trabajo `scene` mide por peinado `hair_<id>_fit` (coronilla, nuca y cara libre), `_height` (≤ 2,25 tiles), `_neck` (las piezas de la cabeza no se hunden en los hombros al inclinarla) y `_above_ground` (tumbado, el pelo puede quedar hasta 0,10 tiles bajo el cuerpo: la cabeza descansa sobre él).
4. Añadir un caso a `ci/box_cases.py` si el peinado es largo, para vigilar que el recuadro de render no lo corta.

**Herramientas.** Un módulo en `models/player/tools/<id>.py` (`make(cloth)` devuelve una `Tool`: piezas de cilindros y elipsoides pegadas a `hand_r`, colores y su `ALT`); la colección se llama `Tool_<id>` con los guiones como guiones bajos. Es común a las dos siluetas y va en la posición de la mano de la silueta 1 (en la 2 queda unos 0,035 tiles, ≈ 5 px, desplazada: aceptado en la ronda 3). Se añade igual que un peinado (`TOOL_MODULES`, catálogo, `pytest`); el CI mide `tool_<id>_grip` (el centro de la herramienta no se mueve más de 0,03 tiles respecto a la mano en sus animaciones).

**Comparación con el render completo (RF-15).** El pelo son miles de hebras con quitaruido y no da el mismo ruido solo que junto al cuerpo: en los píxeles de pelo la diferencia media es de 9/255 y en la ropa de 0,6. Por eso los aspectos con pelo tienen límites propios (ver `ci/player_review.py`): media ≤ 3,6/255 y ≤ 2,3 % de píxeles lejos con cualquier peinado, y ≤ 5,5/255 y ≤ 5,3 % con pelo largo o trenza (que además se mete en el volumen de la ropa gruesa), medidos con las 18 animaciones y un 20 % de margen. Los conjuntos sin pelo siguen en 2/255 y 1,25 %.

**Coste medido del catálogo completo** (`specs/010g-jugador-peinados-herramientas/mediciones.md`): 52 capas, 140 trabajos de capa + 27 de referencia, ≈ 48 h de ejecutor y unas 3 h de reloj hasta tener todas las capas; ningún trabajo de render pasó de 39 min (el plan cuenta 4 s por render, y 20 s en las referencias, donde se midieron hasta 17,6 s). Excepción de RNF-3 para `merge` (límite 360 min; con 2 vCPU tardó 86 min porque codifica 6.366 atlas a WebP, ahora en paralelo, y 16 min en un Mac de 15 núcleos) y `review` (150 min; 9 min en local). El arte completo ocupa 703 MB de WebP (ropa 518, pelo 99, cuerpos 48, herramientas ≈ 1), no va a Git (`assets/player/PROVENANCE.md`) y el APK de prod con él pesa 727 MB: hace falta repartirlo en paquetes de activos antes de publicar. Si una referencia no cabe en 60 min, `.github/workflows/sprites-export-player-reference.yml` renderiza una sola en trozos sin tocar las capas.

## Tests

Los módulos puros (todos menos `blender_*.py`) se prueban con pytest, sin Blender, en el trabajo `sprites-tools` de `ci.yml`, con una cobertura mínima del 80 %:

```
pip install -r requirements-ci.txt
pytest --cov=sprite_export --cov-report=term-missing --cov-fail-under=80
```

Desde `tools/blender/`. `requirements-ci.txt` fija numpy 2.3.4, la versión que trae Blender 5.3; `requirements-local.txt` es solo para un Python local más nuevo. Los módulos con `bpy` (`blender_scene.py`, `blender_render.py`) y los scripts de `ci/` salvo los `player_*` solo se ejecutan dentro de Blender, en el trabajo `sprites-export`.

## Coste de render

La pasada `body` tarda 1 s por fotograma en el CI; la pasada `shadow`, entre 12 y 26 s, porque el suelo receptor cubre todo el lienzo. Un modelo real con muchos fotogramas puede tardar horas con la sombra completa; ver las mediciones y las opciones en `specs/006b-exportacion-blender/tasks.md`. Un lienzo de 1024 cuesta unas 4 veces más por fotograma.

### Recuadro de render (spec 010d)

Una capa del jugador ocupa una parte pequeña del lienzo de 1024. `ModelScene.render_box()` calcula, sin renderizar, el recuadro que contiene el modelo en el fotograma actual: proyecta con la cámara las esquinas de la caja de cada malla ya posada y girada, añade el margen de 64 px y lo recorta al lienzo (`sprite_export/render_box.py`, parte pura). Las hebras de pelo y plumas no cuentan más allá de su malla: las cubre el margen. `ci/box_checks.py` (paso «Box of the frames against a full render» del job `scene` de `sprites-export-player.yml`) renderiza fotogramas completos de varias capas y falla si algo que la exportación conservaría queda fuera del recuadro.

Con `"render_box": true` en el manifiesto (lo ponen `ci/player_manifest.py` para las capas del jugador) el cuerpo se renderiza solo dentro de ese recuadro (render por borde de Blender sin recortar el archivo): el fichero conserva el tamaño del lienzo, lo de fuera queda transparente y el pivote y el recorte son los mismos. La sombra no usa recuadro. `ci/box_checks.py` también compara, con los ajustes reales (eliminación de ruido y 48 muestras), el render por recuadro con el completo: diferencia media ≤ 0,08/255 y tiempo ≤ 50 %.

En las capas del jugador la comprobación `pure_pixels` admite hasta 5 píxeles negros o blancos puros por fotograma (`quality.layer_pure_pixels_max`; perro y gallina siguen en 0): el quitaruido de un render por recuadro deja alguno suelto en un pliegue oscuro (visto: 1 píxel en 1024 × 1024). El contorno oscuro de una capa tiene su propio límite, `quality.layer_outline_max_fraction` (0,18; el general es 0,10): el borde de la tela sobre la holdout es más oscuro que el pelaje de los animales (subido de 0,15 a 0,17 en la 010f, T8, y a 0,18 en la 010g, T6: el conjunto festive-s1 midió 0,1732).

Una referencia del jugador (un aspecto entero en una colección) lleva `"origin_check": false` en su manifiesto: su caja queda descentrada por lo que la ropa añade a un lado (hasta 0,0125 tiles con chaqueta) y su pivote sigue siendo el origen del cuerpo, como en las capas. Una capa no puede desactivarlo (`manifest.layer_origin_check`).

En una pull request, el plan del jugador compara con el último commit de la rama cuyo workflow pasó (no con la base de la PR): un push que no toca ninguna capa no exporta nada, y las referencias solo se renderizan si todas sus capas están en el plan de esa ejecución. Cambiar un conjunto o un peinado exporta también el cuerpo y los rasgos de su silueta (con una herramienta, los de la primera), para poder medir la coherencia y la referencia.

El plan del jugador (`ci/player_plan.py`) calcula los trozos con 3 s por render y 5 min de preparación por trabajo (`player_plan` en `export_config.json`), medidos con el render por recuadro; un trabajo no pasa de 60 min.

Al unir las capas (`ci/player_merge.py`) los atlas salen como **WebP sin pérdida** (`--format png` los deja en PNG): los mismos píxeles —también el color bajo alfa 0— y unos 30 % menos de tamaño; el JSON nombra los archivos `.webp`. `ExportedModel` lee los dos formatos según el archivo que dice el JSON. El WebP con pérdida se descartó: no pasa RF-15.
