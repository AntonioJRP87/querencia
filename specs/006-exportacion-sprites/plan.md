# Plan 006 — Exportación de sprites
Estado: aprobado (4 dic 2026, con los 7 ajustes de la sección 7, ya incorporados a la spec). Dividido en 006a (lógica pura y CI, `specs/006a-exportacion-logica`) y 006b (Blender, modelo de prueba, manifiesto y LEEME, `specs/006b-exportacion-blender`); este plan y la spec 006 son los maestros.
Spec: [spec.md](spec.md) (aprobada, sin dudas abiertas) · Jira: QUER-32 con QUER-147 (render por lotes), QUER-148 (empaquetado de atlas) y QUER-149 (convención documentada), épica QUER-2.
Alcance: herramienta del equipo de arte en `tools/blender/` (Python). No toca `lib/`, Drift, ARB ni `assets/data/`: no aplica la skill `feature-flame` ni los patrones de Bloc, y no hay pantallas. Constitución: principio 7 (tools/ fuera del stack, con tests propios); el resto de principios no se ven afectados.

## 1. Archivos y responsabilidades
Todo bajo `tools/blender/`. Se separa la lógica pura (sin `bpy`, probada con pytest en el CI) de dos adaptadores finos que sí usan Blender (probados a mano con el modelo de prueba).

| Archivo | Responsabilidad | RF |
| --- | --- | --- |
| `export_sprites.py` | Punto de entrada que Blender ejecuta (`blender -b escena_plantilla.blend --python export_sprites.py -- --manifest … [--out …]`). Solo toma los argumentos tras `--`, llama a `cli.main` y sale con su código. | RF-1, RF-2 |
| `export_config.json` | Cifras del GDD §13 y límites: fps (12), atlas máximo (2048), margen (2), lienzos permitidos (512 por defecto, 1024), direcciones por tipo de modelo, tolerancias (0,01 tiles), límites de nombre (48), de fotogramas (999) y de atlas (99), muestras y semilla del render, umbral de alfa de la sombra (0,03), versión de formato ("1"). | RNF-7, RF-3, RF-11 |
| `models/<modelo>.json` | Manifiestos de los modelos. Se crea `models/test-quadruped.json` para el modelo de prueba. | RF-1 |
| `test_assets/make_test_quadruped.py` | Script de Blender que genera el cuadrúpedo de prueba (`idle` y `walk`) en `test_assets/` (el `.blend` generado no se versiona; sí el script). | Criterios |
| `sprite_export/errors.py` | `ExportError` (código, mensaje en español, contexto), `ValidationReport` (lista de errores y avisos) y códigos de salida. | RF-4, RNF-3 |
| `sprite_export/config.py` | Carga y valida `export_config.json` (error de configuración si falta una cifra). | RNF-7 |
| `sprite_export/manifest.py` | Lee el manifiesto a objetos inmutables (`Manifest`, `AnimationSpec`); rechaza claves desconocidas; resuelve rutas relativas al manifiesto. | RF-1, RF-3 |
| `sprite_export/naming.py` | Valida identificadores `[a-z0-9-]` ≤ 48; construye nombres de fotograma, atlas y carpeta; comprueba los límites de 999 y 99. | RF-18 a RF-21 |
| `sprite_export/directions.py` | Orden y nombres de las 8 y 4 direcciones, tabla por tipo, y giro (yaw) de cada dirección según el frente declarado. | RF-2, RF-3, RF-8 |
| `sprite_export/timing.py` | Número de fotogramas y fotograma de origen de cada instante (remuestreo a 12 fps). | RF-6, RF-7 |
| `sprite_export/png_io.py` | Lee y escribe PNG RGBA de 8 bits con `zlib`/`struct` y `numpy` (sin Pillow). | RF-25 |
| `sprite_export/trim.py` | Caja de recorte (alfa > 0), recorte y limpieza de la sombra (RGB 0, alfa bajo el umbral a 0), detección de vacío y de contacto con el borde. | RF-13 a RF-16, RF-24 |
| `sprite_export/packer.py` | Empaquetado MaxRects en varios atlas, determinista. Solo trabaja con tamaños. | RF-17, RF-27, RF-28 |
| `sprite_export/atlas.py` | Compone cada atlas en memoria (un atlas a la vez), con margen extruido, y lo recorta al rectángulo usado. | RF-26, RF-28 |
| `sprite_export/atlas_json.py` | Construye el JSON del modelo y calcula el pivote recortado. Serialización ordenada y determinista. | RF-22, RF-23 |
| `sprite_export/validation.py` | Validaciones previas puras (manifiesto, nombres, rangos, lienzo, direcciones, límites de fotogramas). Acumula todos los errores. | RF-3, RF-4 |
| `sprite_export/output.py` | Carpeta temporal, bloqueo, registro de lo escrito, confirmación (commit) con diario y recuperación. | RF-29 a RF-31 |
| `sprite_export/progress.py` | Líneas de progreso y estimación de tiempo, con reloj inyectado. | RF-12 |
| `sprite_export/pipeline.py` | Orquesta el flujo completo contra una interfaz `Renderer` (que en las pruebas es falsa). | RF-1, RF-4, RF-29 |
| `sprite_export/cli.py` | Argumentos, códigos de salida, resumen final y peso en MB. | RF-2, RF-32 |
| `sprite_export/verify.py` | Reconstruye cada fotograma desde atlas + JSON y lo compara con el render sin recortar. Lo usan pytest y el artista (`python3 verify.py <salida> <raw>`). | Criterios |
| `sprite_export/blender_scene.py` | (`bpy`) Importa el modelo a la escena plantilla, ignora sus cámaras y luces con aviso, comprueba origen y desplazamiento, coloca la acción y gira el modelo. | RF-3, RF-5, RF-8, RF-10 |
| `sprite_export/blender_render.py` | (`bpy`) Implementa `Renderer`: render de las pasadas `body` y `shadow` a PNG temporal con semilla y muestras fijas. | RF-7, RF-9, RF-11 |
| `requirements-ci.txt` · `pytest.ini` | Dependencias del CI (`pytest`, `numpy`, `pytest-cov`) y configuración de pruebas y cobertura. | RNF-5, RNF-6 |
| `tests/` | Pruebas con pytest (sección 6). | RNF-6 |
| `LEEME.md` (modifica) | Convenciones del pipeline y contrato del artista (QUER-149). | Criterios |
| `../../.github/workflows/ci.yml` (modifica) | Trabajo propio `sprites-tools` sin Blender. | RNF-6 |
| `../../.gitignore` (modifica) | Añade `.pytest_cache/` y `.coverage`. `build/` ya está ignorado (salida por defecto). | RF-2 |

## 2. Entidades y flujo
No hay casos de uso `Either` ni tiempo de dominio: es una herramienta. El único reloj es el del progreso, que se inyecta en `progress.py`.
Entidades (inmutables): `Config`, `Manifest`, `AnimationSpec(name, action, start, end, loop)`, `FramePlan(animation, direction, index, source_frame)`, `RenderedFrame(plan, body_path, shadow_path)`, `TrimmedFrame(plan, pass, rect_size, offset, empty)`, `Placement(atlas_index, x, y)`.
Interfaz `Renderer`: `prepare(manifest) -> list[error]` (comprobaciones de escena), `render(frame_plan, canvas, shadow) -> (body_png, shadow_png | None)`, `pivot(canvas) -> (x, y)`.

Flujo (`pipeline.run`):
1. Bloquear la carpeta de salida y recuperar un commit a medias si lo hay (RF-29, RF-31).
2. Validar lo puro, luego `renderer.prepare` (RF-3). Si hay errores: informar de todos, soltar el bloqueo, salir sin tocar nada (RF-4).
3. Planificar fotogramas (RF-6, RF-7, RF-20), renderizar uno a uno a la carpeta temporal, recortar y guardar el fotograma recortado; solo se guardan metadatos en memoria.
4. Comprobar vacío/borde/tamaño (RF-13 a RF-17), empaquetar cada pasada, comprobar el límite de 99 atlas (sección 7).
5. Componer cada atlas y escribir el PNG y el JSON en la carpeta temporal.
6. Confirmar (commit, sección 3.5) y mostrar el resumen (RF-32).
Cualquier `ExportError` o interrupción en 2-5 deja la salida intacta y limpia la carpeta temporal.

## 3. Lógica no trivial (pseudocódigo)
**3.1 Fotogramas de una animación (RF-6, RF-7)**
```
dur   = (end - start + 1) / source_fps               # extremos incluidos
n     = max(1, half_up(dur * 12))                    # half_up(x) = floor(x + 0.5 + 1e-9)
for i in 0..n-1:
    f = start + half_up(i * source_fps / 12)
    f = min(f, end)                                  # repite si source_fps < 12
```
Con bucle, el último fotograma no repite el primero (`start + dur` no se incluye). Sin bucle y con más de un fotograma, los instantes se reparten de `start` a `end` (`f = start + half_up(i * (end - start) / (n - 1))`), de modo que el último fotograma es siempre `end`; con un salto exacto de la acción da lo mismo que la fórmula anterior.

**3.2 Giro por dirección (RF-8, RF-3)**
La cámara de la plantilla (giro 45°, elevación 30°) mira hacia −X, +Y, así que «hacia la cámara» (`s`) es la dirección de mundo (+1, −1). Ángulo de mundo de cada dirección: `s` −45°, `sw` −90°, `w` −135°, `nw` 180°, `n` 135°, `ne` 90°, `e` 45°, `se` 0°. Las 4 diagonales caen sobre los ejes del mapa (−Y, −X, +Y, +X).
```
yaw(direction) = world_angle(direction) - world_angle(front)   # front ∈ {+X,-X,+Y,-Y}
```
Se aplica a un vacío padre en el origen del mundo (el modelo no se toca). Esta tabla se verifica en la prueba manual con el cuadrúpedo (la cabeza debe mirar a la cámara en `s`).

**3.3 Recorte y pivote (RF-22, RF-24)**
```
box = bbox(alpha > 0)                    # por pasada; cuerpo y sombra por separado
if body empty: error(frame)              # RF-13
if body toca el borde del lienzo: error  # RF-14; en la sombra solo aviso (RF-15)
if shadow empty: marca "shadow_empty"    # RF-16
offset = (box.x0, box.y0)                # desde arriba a la izquierda del lienzo
pivot_canvas  = pivot(canvas)            # proyección del origen
pivot_trimmed = pivot_canvas - offset
```
Coordenadas en píxeles, con decimales, origen arriba a la izquierda y bordes de píxel (un lienzo de 512 tiene su centro en 256,0; es el «píxel (255,5)» del LEEME, en índices de píxel). `pivot` se calcula proyectando el origen con la cámara; la prueba manual comprueba que da `canvas / 2` en x e y. Con lienzo 1024 la cámara aumenta su `ortho_scale` para mantener los px por tile.

**3.4 Empaquetado (RF-17, RF-26 a RF-28)**
```
rects = [(w+4, h+4, id)]                 # 2 px de margen por lado
if any(w+4 > 2048 or h+4 > 2048): error(frame)       # RF-17
for heuristic in (BSSF, BAF, BL), order in (por área desc, por altura desc):
    bins = []
    for r in sorted(rects, key=(order, id)):          # id = desempate estable
        place r en el primer bin abierto donde la heurística lo encaje, o abrir uno
    candidatos.append(bins)
elegir el de menos atlas; empate: menor área total; empate: orden fijo de la lista
atlas_size = rectángulo ocupado, redondeado a múltiplo de 4 (≤ 2048)
```
MaxRects mantiene la lista de rectángulos libres máximos y la poda tras cada colocación. No se giran fotogramas. Los fotogramas de una animación pueden quedar en varios atlas (RF-27).

**3.5 Escritura y confirmación (RF-29 a RF-31)**
```
lock = create(out/.querencia_export.lock, O_EXCL)     # si existe: error, indicar quién y cómo borrarlo
recover()                                             # si hay out/.querencia_commit: deshacer
staging = out/.querencia_tmp/ (se vacía al empezar)
... escribir todo en staging ...
commit():
    ignorar SIGINT/SIGTERM
    escribir out/.querencia_commit (diario: ficheros antiguos y nuevos)
    mover los ficheros listados en el registro anterior a out/.querencia_backup/
    mover los ficheros de staging a out/
    escribir el nuevo registro .querencia_export
    (fsync de los ficheros de staging, del diario y, tras los movimientos, de las carpetas)
    borrar el diario (punto de confirmación), luego backup y staging; restaurar señales
recover(): si hay diario, devolver los backup a su sitio y borrar lo nuevo; luego borrar diario
al entrar (sin diario): borrar backup, staging y diario temporal que hubieran quedado
```
Los archivos ajenos no se mueven nunca. Interrumpir durante el render, el recorte o el empaquetado (la inmensa mayoría del tiempo) deja la salida intacta. Un apagón durante el commit (milisegundos) deja un estado que el siguiente arranque repara solo (ver sección 7).

**3.6 Comprobaciones de escena previas al render (`prepare`, RF-3, RF-5)**
```
append del objeto/colección del manifiesto a la escena plantilla (copia; el .blend no se guarda)
ignorar cámaras y luces del modelo (aviso)
bbox del modelo en reposo: |min_z| ≤ 0,01 y |centro_x|, |centro_y| ≤ 0,01  (tiles)
por animación: muestrear los fotogramas planificados; el origen del objeto y las cabezas
  de los huesos raíz del armazón no se desplazan > 0,01 tiles respecto al primer fotograma
```
La comprobación de vacío, de borde del lienzo y de tamaño no se puede hacer hasta renderizar (RF-13, RF-14, RF-17).

## 4. Interfaz (consola, no hay pantallas)
No hay Bloc: la herramienta se maneja por consola. «Estados» de la salida, siempre en español y con el modelo/animación/campo afectado (RNF-3):
- Inicio: modelo, tipo, direcciones, carpeta de salida.
- Validación: lista de todos los errores y avisos, y salida con código de error (RF-4).
- Progreso (RF-12): una línea por animación y dirección terminadas («walk · sw: 12/12») y, tras el primer fotograma, «tiempo restante estimado».
- Avisos: cámaras/luces ignoradas, sombra tocando el borde.
- Error de render o de empaquetado: nombre del fotograma, motivo y «la salida anterior no se ha tocado».
- Bloqueo: quién bloquea y cómo borrar el archivo si quedó obsoleto.
- Resumen (RF-32): animaciones, direcciones, fotogramas y atlas por pasada, tamaño de cada atlas y peso total en MB.
Códigos de salida: 0 bien, 1 validación, 2 render o empaquetado, 3 bloqueada, 4 uso incorrecto.

## 5. Fuera del código
- `export_config.json`, manifiestos y modelo de prueba: ver sección 1. No hay JSON en `assets/data/`, ni ARB, ni esquema de Drift (RNF-7, constitución 6).
- Formato del JSON del modelo `<modelo>.json` (versión "1"; RF-22, RF-23): `format`, `unit` ("px"), `fps`, `model`, `type`, `canvas`, `directions`; por animación `name`, `loop`, `directions` y, por dirección, la lista ordenada de fotogramas con `name`, `index`, y para `body` y `shadow` (esta última con `empty` o ausente si el manifiesto dice `shadow: false`): `atlas`, `rect` (x, y, w, h), `offset` (x, y), `pivot_canvas` y `pivot_trimmed`. Además la lista de atlas con nombre, ancho y alto.
- `LEEME.md`: convención de nombres, direcciones, margen, pivote, formato del JSON, contrato del artista (origen en el centro de la base con tolerancia de 0,01 tiles; `"frente"` en el manifiesto, `−Y` por defecto, admite ±X/±Y) y cómo lanzar la orden y los tests (RF-1, QUER-149).
- CI: job `sprites-tools` en `ci.yml` con Python 3.13, `pip install -r tools/blender/requirements-ci.txt`, `pytest --cov` con `--cov-fail-under=80` sobre los módulos puros (se excluyen `blender_*.py`). Las acciones se fijan por SHA y se verifican con `gh api` antes de pedir aprobación; `numpy` se alinea con la versión que trae Blender 5.3.

## 6. Decisiones técnicas
| # | Decisión | Alternativa descartada | Motivo |
| --- | --- | --- | --- |
| D1 | Núcleo puro + dos adaptadores finos con `bpy`; el flujo completo se prueba con un `Renderer` falso | Un solo script con `bpy` | La mayoría del riesgo (nombres, remuestreo, empaquetado, commit) se prueba en el CI sin Blender (RNF-6) |
| D2 | Blender renderiza a PNG temporal y el núcleo lo lee con su propio lector/escritor PNG (`zlib`, `struct`, `numpy`) | Leer `bpy.data.images` (espacio de color y alfa dependientes de Blender) o Pillow (no aprobado) | Píxeles exactos de 8 bits y alfa recto, y todo lo posterior es puro y probable |
| D3 | Fotogramas recortados a disco; en memoria solo metadatos y un atlas a la vez | Todo en memoria | Un jugador con 19 animaciones × 8 direcciones × 2 pasadas puede superar 2 GB |
| D4 | MaxRects propio, con varias heurísticas y órdenes y elección del mejor resultado | Estantes simples o `rectpack` (dependencia no aprobada) | «Lo menos posible de atlas» (HU-3) sin dependencias; determinista |
| D5 | Atlas ajustado al rectángulo usado, múltiplo de 4 | Siempre 2048 × 2048 | Menos memoria de texturas (GDD §13); potencia de 2 no exigida por la spec |
| D6 | El pivote se calcula con la cámara y se guarda en lienzo y recortado | Constante 255,5 | Spec: «se calcula, no se fija»; sirve para cualquier lienzo |
| D7 | Giro por un vacío padre en el origen del mundo | Rotar el objeto del artista | No modifica el modelo ni anima sobre su rotación |
| D8 | Importar por copia (`append`) y no guardar nunca el `.blend` | Enlazar la biblioteca | Evita ediciones sobre datos enlazados y garantiza RF-10 |
| D9 | Commit con diario y recuperación | Mover ficheros sin diario o intercambio atómico de directorios | Mantiene archivos ajenos en la carpeta (decisión 3 del usuario) |
| D10 | Un JSON por modelo | Un JSON por atlas | La estructura pedida (animaciones → direcciones → fotogramas → atlas) es del modelo (ver sección 7) |
| D11 | Desplazamiento «en el sitio»: origen del objeto y cabezas de huesos raíz | Solo el origen del objeto | Con un armazón, el origen del objeto no se mueve aunque el personaje sí |
| D12 | Códigos de salida distintos y lista completa de errores de validación | Fallar en el primer error | El artista corrige todo a la vez antes de un render largo |
| D13 | Umbral de sombra a 0,03 (el del script actual) en la config | Constante | RNF-7 |

## 7. Puntos que cambian o precisan la spec (aprobados y ya aplicados a la spec)
1. **Límite de 99 atlas (RF-3 y caso límite).** El número de atlas solo se conoce tras renderizar y empaquetar; se comprueba entonces, antes de escribir (como RF-17). Propuesta: sacarlo de RF-3 y de «error de validación».
2. **JSON por modelo (RF-21 y RF-22).** RF-21 habla de un JSON por atlas y RF-22 de uno con la estructura completa del modelo. Se implementa un JSON por modelo (`<modelo>.json`) y solo los PNG llevan el nombre `<modelo>_<pasada>_<NN>`. Propuesta: reescribir RF-21.
3. **Carpeta de salida (RF-2, RF-18).** `--out` es la carpeta del modelo (por defecto `build/sprites/<modelo>/`), y puede contener archivos ajenos. Propuesta: aclarar RF-18 para que «carpeta propia» sea esa carpeta de salida.
4. **Apagón en el commit (RF-29).** Garantizado: Ctrl+C, cierre y apagón fuera del commit. Un apagón durante el commit (milisegundos) deja la carpeta en un estado intermedio que el siguiente arranque repara automáticamente; no es «intacta» hasta ese arranque. Un intercambio atómico de directorios lo evitaría, pero choca con conservar archivos ajenos.
5. **Dependencia nueva (RNF-5).** Se necesita `pytest-cov` (o `coverage`) en el CI para medir el 80 %. Está aprobado `pytest` y `numpy`, no esta.
6. **Manifiesto.** Se añaden dos campos que la spec no nombra: el armazón animado (por defecto, el único del modelo; error si hay varios o ninguno) y el tipo de modelo (RF-3 lo exige para la tabla de direcciones).
7. **Opción `--keep-raw`.** Se conservan los renders sin recortar en una carpeta para el criterio «píxel a píxel». No cambia ningún RF.

## 8. Estrategia de tests
Sin Flutter, mocktail ni bloc_test (no hay Dart). pytest, con `numpy` y sin Blender; las pruebas siguen el patrón éxito, error y vacío por módulo. Un `FakeRenderer` produce PNG sintéticos deterministas (formas con alfa) y puede fallar o interrumpirse en un fotograma dado.

| Módulo | Pruebas | RF |
| --- | --- | --- |
| naming | Identificadores válidos e inválidos (mayúsculas, guion bajo, longitud 48 y 49, vacío); nombres de fotograma y atlas; límites 999/99 | RF-19 a RF-21 |
| directions | Orden de 8 y de 4; tabla por tipo; error si no coincide o el tipo es desconocido; yaw por frente (los 4 frentes ±X, ±Y; tabla de 8 direcciones) | RF-2, RF-3, RF-8 |
| timing | 1 s a 24 fps → 12 fotogramas; 25 fotogramas a 24 fps (sin bucle) → 13 y último = `end`; bucle sin repetir el primero; 6 fps repite; un fotograma → 1; empate .5 al alza | RF-6, RF-7 |
| png_io | Ida y vuelta, alfa 0 y 255 y parciales, filtros PNG de lectura, error con PNG no RGBA de 8 bits | RF-25 |
| trim | Caja con alfa > 0, vacío, contacto con el borde, limpieza de sombra bajo el umbral, sombra vacía permitida | RF-13 a RF-16, RF-24 |
| packer | Sin solapes, dentro de 2048, varios atlas, fotograma de 2044 y de 2045, determinismo (misma entrada, mismo resultado), no peor que el orden simple | RF-17, RF-27, RF-28 |
| atlas | Margen extruido de 2 px, tamaño múltiplo de 4, tamaño ≤ 2048, recolocar con el desplazamiento reproduce el fotograma | RF-26 |
| atlas_json | Contenido completo (campos de RF-22), orden fijo, pivote recortado, sombra vacía marcada, `shadow: false`, JSON idéntico en dos ejecuciones | RF-22, RF-23, RNF-1 |
| manifest/validation | Campos obligatorios, claves desconocidas, lienzo no permitido, rango invertido, sin animaciones, nombre repetido, frente no admitido, todos los errores a la vez | RF-1, RF-3, RF-4 |
| output | Escritura en temporal, commit correcto, archivos ajenos intactos, registro solo con lo escrito, bloqueo existente → error, interrupción simulada en cada paso (render, empaquetado, commit) con salida anterior intacta, recuperación de commit a medias, 4 direcciones | RF-29 a RF-31 |
| progress | Una línea por animación y dirección, estimación con reloj falso | RF-12 |
| pipeline | Flujo completo con `FakeRenderer`: nombres, atlas, JSON, resumen y peso; errores de vacío, borde, tamaño y 99 atlas abortan sin tocar la salida; `verify.py` reconstruye cada fotograma píxel a píxel | RF-1, RF-4, RF-13 a RF-17, RF-32 |
| cli | Códigos de salida, `--out` opcional con valor por defecto | RF-2 |

**Comprobaciones con Blender (modelo de prueba; se ejecutan en el job `sprites-export` del CI y arte revisa los artefactos):** exportación con 8 y con 4 direcciones; en `s` el cuadrúpedo mira a la cámara; pivote = `canvas / 2`; comparación píxel a píxel con `--keep-raw` y `verify.py`; hash del `.blend` del modelo igual antes y después (RF-10); modelo con cámara y luz propias (aviso, RF-5); origen fuera del centro, acción que desplaza el origen, acción inexistente (RF-3, RF-4); interrupción a mitad (RF-29; solo con las pruebas de pytest, no se puede simular en el CI); dos exportaciones seguidas con JSON idénticos (RNF-1); salida de código de Blender en error.

## 9. Cobertura de RF
| RF | Parte |
| --- | --- |
| RF-1, RF-2 | `export_sprites.py`, `cli.py`, `manifest.py`, `pipeline.py` |
| RF-3, RF-4 | `validation.py`, `config.py`, `directions.py`, `naming.py`, `blender_scene.py` (`prepare`) |
| RF-5, RF-8, RF-10 | `blender_scene.py` |
| RF-6, RF-7 | `timing.py` |
| RF-9, RF-11 | `blender_render.py` |
| RF-12 | `progress.py` |
| RF-13 a RF-17 | `trim.py`, `packer.py`, `pipeline.py` |
| RF-18 a RF-21 | `naming.py`, `output.py` |
| RF-22, RF-23 | `atlas_json.py` |
| RF-24 a RF-28 | `trim.py`, `png_io.py`, `packer.py`, `atlas.py` |
| RF-29 a RF-31 | `output.py` |
| RF-32 | `cli.py` |
| RNF-1 | semilla y muestras fijas, JSON ordenado |
| RNF-2 | no se toca `lib/`, `assets/` ni `pubspec.yaml` |
| RNF-3 | `errors.py`, mensajes de `validation.py` y `cli.py` |
| RNF-4 | `export_sprites.py` y el job `sprites-export` del CI (Linux, `blender -b`) |
| RNF-5 | `requirements-ci.txt`, `export_sprites.py` sin imports ajenos a Blender |
| RNF-6 | `tests/`, `pytest.ini`, job `sprites-tools` |
| RNF-7 | `export_config.json`, `config.py` |

## 10. Tamaño
Salen unas 16 tareas de 20-30 min. La skill pide proponer dividir la spec si pasan de 10: se propone **006a** (lógica pura, pytest y CI: naming, directions, timing, png_io, trim, packer, atlas, atlas_json, validation, output, pipeline, cli) y **006b** (adaptadores de Blender, modelo de prueba, manifiesto, prueba manual y LEEME), con la 006 como maestra.
