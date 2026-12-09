# Plan 007 — Modelos de la prueba vertical: perro border collie y gallina
Estado: aprobado (5 dic 2026; decisiones D-1 a D-6 resueltas por el usuario; los umbrales «(cal.)» se calibran con el primer render y se le enseñan antes de fijarlos). Spec: specs/007-modelos-prueba-vertical/spec.md · Jira: QUER-33 (150, 151). Sin código en esta fase. No toca lib/.

## 1. Umbrales de calidad (para tu revisión)
Los marcados **(cal.)** son valores de partida que se calibran con el primer render real y se te enseñan antes de fijarlos; el resto salen de la spec.

| Comprobación | Dónde | Umbral | RF |
| --- | --- | --- | --- |
| Altura del perro a la cruz | Blender, primer fotograma del reposo, marcador `Withers` | 0,5 a 0,7 tiles (30 % ± 5 puntos de 2 tiles; nominal 0,6) | RF-9 |
| Altura de la gallina de pie, cresta incluida | Blender, primer fotograma del reposo, punto más alto del modelo | 0,4 a 0,6 tiles (25 % ± 5; nominal 0,5) | RF-9 |
| Cabeza / longitud del cuerpo (perro) | Blender, marcadores `Chest`, `Rump`, `Nape`, `Nose` | 0,30 a 0,40 (0,35 ± 0,05 de la longitud del tronco). Tronco = distancia pecho-grupa en planta; cabeza = nuca-hocico | RF-8 |
| Patas del perro, codo al suelo / altura a la cruz | Blender, marcador `Elbow` | 0,50 a 0,60 | RF-8 |
| Duración de cada animación | Blender (rango de origen a 24 fps) | Perro: reposo 48 fotogramas de origen, caminar 19 o 20, correr 16. Gallina: reposo 48, caminar 19 o 20, comer 24 (± 1 fotograma de origen) | RF-13 |
| Fotogramas de salida | Imágenes | Perro 24 + 10 + 8; gallina 24 + 10 + 12, en las 8 direcciones (lo comprueba también la 006) | RF-19 |
| Distancia al borde del lienzo | Imágenes, todos los fotogramas | Alfa 0 en el marco exterior de 4 px (la 006 ya aborta si toca el borde: esto es un margen de seguridad) **(cal.)** | RF-10 |
| Píxeles puros | Imágenes | 0 píxeles con alfa ≥ 128 y RGB igual a (0,0,0) o (255,255,255) | RF-7 |
| Tono de la gallina («un solo color») | Blender, materiales del plumaje | Tono (HSV) de todos los materiales del plumaje dentro de ± 8° del tono base; solo cambia la luminosidad | RF-7 |
| Color casi uniforme | Imágenes, el primer fotograma de cada animación | Se divide el cuerpo en bloques de 16 × 16 px totalmente opacos (alfa ≥ 250). Una desviación típica de la luminancia (0 a 255) menor de 2,0 marca el bloque como «liso». Fallo si más del 15 % de los bloques son lisos **(cal.)** | RF-5, RF-19 |
| Contorno oscuro | Imágenes, el primer fotograma de cada animación | Píxeles de borde (alfa de 40 a 215 con un vecino opaco) con luminancia menor del 70 % de la de los píxeles opacos a 3 px: fallo si superan el 10 % del borde **(cal.)** | RF-6, RF-19 |
| Salto de bucle | Imágenes, por animación y dirección, pasada `body` | Salto = media de \|ΔRGB\| ponderada por alfa (peso = máx(α1, α2)). El salto del último al primero ≤ 1,5 × el mayor salto entre consecutivos. Con un suelo absoluto de 0,5 niveles de gris para el reposo, donde los saltos son casi nulos (D-3 aprobada) | RF-20 |
| Zancada del perro | Blender, huesos de las patas | Velocidad implícita = recorrido del pie apoyado / duración del apoyo (2 ciclos por clip, decisión del 8 dic): caminar 3 ± 0,3 tiles/s y correr 5 ± 0,5 tiles/s. D-1 aceptada: «caminar» es un trote. | RF-15 |
| Frente | Lámina | En «s» se ve la cara (revisión manual) y la comprobación de escena de la 006 | RF-26 |
| Atlas | Imágenes | ≤ 2048 × 2048 px; tamaño en MB y px en el resumen | RNF-4, RF-23 |

Todas las comprobaciones de Blender leen marcadores (objetos vacíos con nombre fijo, creados por el script) y la animación aplicada, no la geometría de pelo.

## 2. Decisiones (resueltas el 5 dic 2026)
- **D-1 (aceptada).** El «caminar» del perro es un trote vivo, lo natural junto a una persona, y se comprueba contra 3 y 5 tiles/s. Para la spec de integración: revisar las velocidades del jugador (3 tiles/s son unos 2,5 m/s si el jugador mide 2 tiles, ≈ 1,70 m). La gallina no tiene velocidad en `controls_rules`: su zancada se registra sin cifra.
- **D-2 (decidida).** Cabeza = 0,35 ± 0,05 de la longitud del tronco (proporción real); actualizados la spec, este plan y docs/gdd.md, sección 13.
- **D-3 (aprobada).** Suelo absoluto de 0,5 niveles de gris en el salto de bucle.
- **D-4 (aprobada).** Pillow fijado (13.0.0, rueda cp313 manylinux x86_64 comprobada en PyPI), solo en `requirements-ci.txt` (y en el local si hace falta otra versión por el Python), solo para láminas y GIF en el CI. La exportación en Blender no instala nada. Sin codificador GIF propio.
- **D-5 (aprobada).** `render.denoise` y `render.sample_clamp` en `export_config.json`, aplicados en `blender_render.py`, con tests y LEEME.
- **D-6 (aprobada).** Las rutas de `sprites-export.yml` excluyen con `!` las carpetas de los modelos nuevos.

## 3. Archivos y responsabilidades
### 3.1 Modelos (Blender, en el CI)
- `tools/blender/models/border-collie.json` y `models/hen.json`: manifiestos (tipo `dog` y `farm_animal`, 8 direcciones, lienzo 512, `shadow: false`, `front: -Y`, animaciones con rangos de origen a 24 fps; `blend` apunta a `generated/`).
- `tools/blender/models/border_collie/` y `models/hen/`: el paquete de scripts de cada modelo: `build.py` (punto de entrada que crea la colección y el armazón y guarda el `.blend`), `anatomy.py` (malla: cuerpo, cabeza, orejas, patas, cola; marcadores `Withers`, `Chest`, `Rump`, `Nape`, `Nose`, `Elbow`), `fur.py` o `feathers.py` (pelo con curvas de pelo y semilla fija; plumas como pétalos solapados), `materials.py` (nodos: color base, mezcla de pelo claro y oscuro, ruido fractal al 35 % multiplicado de la guía), `rig.py` (huesos) y `animations.py` (acciones `idle`, `walk`, `run` / `eat` a 24 fps).
- `tools/blender/models/common/`: utilidades compartidas (creación de marcadores, huesos, curvas de ciclo, materiales de pelo y pluma, semillas).
- `tools/blender/models/generated/`: salida de los scripts (`*.blend`, no versionada: `.gitignore`).
- Colección fuente, armazón y acciones con los nombres que declaran los manifiestos (contrato del artista de la 006: origen en el centro de la base, animaciones en el sitio).

### 3.2 Comprobaciones puras (pytest, sin Blender)
- `sprite_export/quality.py`: funciones puras sobre arrays: `edge_margin`, `pure_pixels`, `flat_blocks`, `dark_outline`, `loop_jump` y `consecutive_jumps`, y el cálculo de proporciones a partir de números. Devuelven resultados con valores medidos, no solo bien o mal.
- `sprite_export/sheet.py`: lámina de revisión: coloca los primeros fotogramas de las 8 direcciones, dibuja la barra de 2 tiles y la sombra elíptica provisional; compone la lámina conjunta. Usa `png_io`.
- `sprite_export/gifs.py`: un GIF por animación y dirección (según D-4).
- `sprite_export/vertical_config.py` (o un bloque nuevo en `export_config.json`): los umbrales de la sección 1, no fijos en el código (como el GDD pide para las reglas).

### 3.3 Comprobaciones de CI
- `tools/blender/ci/model_checks.py` (Blender): mide en el `.blend` generado las alturas, proporciones, patas, rangos de origen, tono de los materiales del plumaje, velocidad implícita de zancada y semillas fijas; una línea `CHECK nombre: OK` por comprobación, como `scene_checks.py`.
- `tools/blender/ci/vertical_checks.py` (Python): lee los atlas y el JSON de la salida, reconstruye los fotogramas, aplica `quality.py`, genera láminas y GIF en una carpeta de artefactos y escribe el resumen (tabla de umbrales con el valor medido, tamaños de atlas).

### 3.4 Workflows
- `.github/workflows/sprites-export-model.yml` (reutilizable, `workflow_call` con `model` y `timeout`): reutiliza los pasos del `sprites-export.yml` (Blender por SHA-256 con caché, `pip install -r requirements-ci.txt`), genera el modelo, pasa `model_checks.py`, exporta con `--keep-raw`, pasa `vertical_checks.py` y sube salida, renders, registro y láminas con `if: always()` marcados como fallidos si es el caso.
- `.github/workflows/sprites-export-border-collie.yml` y `...-hen.yml`: llamadores finos con `paths` = el script del modelo, su manifiesto, `models/common/**`, `tools/blender/sprite_export/**`, `export_config.json`, `export_sprites.py`, `ci/**` y el workflow. Los timeouts salen de la medición (3.6).
- Ninguna acción nueva: se reutilizan las ya fijadas por SHA (checkout, setup-python, cache, upload-artifact).

### 3.5 Cambio mínimo en la herramienta de la 006 (D-5)
- `export_config.json`: `render.denoise` (OpenImageDenoise) y `render.sample_clamp`.
- `sprite_export/config.py` y `sprite_export/blender_render.py`: leen y aplican los dos valores; tests de configuración y `LEEME.md`.

### 3.6 Medición del tiempo (RF-22)
Primera tarea con Blender: exportar el perro con pelo en el CI con tiempos por pasada (`QUERENCIA_RENDER_TIMING`) y fijar el timeout de cada job con un 50 % de margen sobre lo medido. Si el render del perro supera 20 minutos, se baja la densidad del pelo o las muestras (`samples_body`), una cosa cada vez, con la medición anotada.

## 4. Lógica no trivial
- **Salto de bucle** (RF-20): para una animación y dirección, `d[i] = MAE_alfa(frame[i], frame[i+1])` con `MAE_alfa(a, b) = Σ w · mean(|RGB_a − RGB_b|) / Σ w`, `w = max(α_a, α_b)/255`. Fallo si `d_cierre > 1,5 · max(d[0..N-2], suelo)`, con `d_cierre = MAE_alfa(frame[N-1], frame[0])`.
- **Bloques lisos** (RF-5): se recorre la rejilla de 16 × 16 px; un bloque cuenta solo si todos sus píxeles tienen alfa ≥ 250; `liso` si `std(luminancia) < 2,0`. Si no hay bloques completamente opacos, es error de configuración (el modelo es demasiado pequeño para medir).
- **Contorno oscuro** (RF-6): para cada píxel de borde (40 ≤ alfa ≤ 215 con un vecino a 1 px con alfa ≥ 250), se compara su luminancia con la media de los opacos a 3 px; cuenta como oscuro si es < 0,7 de esa media.
- **Zancada** (RF-15): en Blender se evalúa el hueso del pie en el espacio del cuerpo durante la fase de apoyo (pie por debajo de 2 cm sobre el suelo); `recorrido` = distancia recorrida por el pie en apoyo; `velocidad = recorrido / duración_del_apoyo` (no entre el ciclo entero; decisión del 8 dic, 2 ciclos por clip).
- **Alturas y proporciones**: tomadas de los marcadores en el fotograma de origen inicial del reposo con la pose aplicada.

## 5. Interfaz y datos fuera de Dart
No hay Bloc ni pantallas, ni textos de la app, ni cambios de Drift ni de assets/data. El único cambio fuera de tools/ es la fila «Tamaño del jugador» de docs/gdd.md (RF-11), ya hecho al escribir esta spec.

## 6. Decisiones técnicas
| # | Decisión | Alternativa descartada | Motivo |
| --- | --- | --- | --- |
| D7-1 | Marcadores (vacíos con nombre) para medir | Medir sobre el bounding box de la malla con pelo | El pelo y la cresta alteran el bounding box; los marcadores son la anatomía y no cambian al ajustar el pelo |
| D7-2 | Pelo con curvas de pelo de Blender y semilla fija | Texturas de pelo pintadas sobre la malla | La guía pide mechones con dirección y borde del propio pelo; las texturas planas darían contorno liso |
| D7-3 | Workflow reutilizable + un llamador por modelo | Un solo workflow con matriz y filtro por rutas | `paths` es nativo por workflow; un filtro propio necesitaría una acción nueva |
| D7-4 | Umbrales en la configuración, no en el código | Constantes en `quality.py` | Misma regla que las reglas de juego: se ajustan tras las pruebas sin tocar código |
| D7-5 | Pasada `body` sola (`shadow: false`) | Mantener la sombra renderizada | 12 a 26 s por fotograma de sombra no cabe; QUER-383 |

## 7. Estrategia de tests
- pytest (sin Blender, 80 % mínimo, hoy 100 %): `quality.py`, `sheet.py`, `gifs.py` y la lectura de los umbrales, cada comprobación con un caso de éxito, de fallo y de borde, con imágenes sintéticas pequeñas (rellenos lisos, contornos negros, píxeles puros, bucles con tirón y sin él). Tests de los workflows (como `test_workflow.py`): acciones por SHA, rutas, `if: always()`, timeouts.
- Blender (CI): `model_checks.py` (una línea por comprobación) y `vertical_checks.py`; los scripts de modelado quedan verificados porque el job exporta el modelo real.
- Manual (tuyo): láminas y GIF, contra la guía, con un máximo de 3 rondas.

## 8. Riesgos
- El pelo en Cycles puede tardar mucho más que el cuerpo sin pelo; se mide primero (3.6).
- Los umbrales marcados (cal.) pueden dar falsos fallos con negro y blanco puros del pelaje; se calibran con el primer render y se te enseñan.
- La zancada natural y las velocidades del jugador no casan (D-1).
- Un modelo hecho solo por script puede quedar «de juguete»: se detecta en la revisión manual, con ≤ 3 rondas; si no se alcanza la calidad, se anota qué falta antes de producir el resto.

## 9. Orden previsto (para las tareas)
1. Umbrales y utilidades puras (`quality.py`, configuración). 2. Láminas y GIF. 3. Cambio de render para el ruido (D-5). 4. Modelo del perro y medición de tiempo. 5. Animaciones del perro y comprobaciones de Blender. 6. Workflows. 7. Gallina. 8. Revisión de arte y cierre. (El plan tendrá más de 10 tareas: se dividirá en 007a lógica y CI y 007b modelos, como la 006.)

Nota de cierre (9 dic 2026): los dos llamadores por modelo se sustituyeron por un solo workflow (`sprites-export-vertical.yml`) porque la lámina conjunta necesita los dos modelos en la misma ejecución; por eso RF-17 se cumple por conjunto (un cambio en un modelo renderiza los dos, en paralelo) y no por modelo.
