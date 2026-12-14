# Tareas 010b — Jugador por capas: lógica de la herramienta por capas
Estado: aprobado (12 dic 2026)

Hija de specs/jugador/: la spec y el plan maestros se aprobaron el 12 dic 2026. Los RF, RNF y decisiones (D-n) son los de la maestra y no se copian aquí, para que no se desincronicen.

**Propuesta de división.** La 010b del plan (apartado 12) da unas 19 tareas, así que se propone dividirla en dos:
- **010b, esta:** lógica pura de `tools/blender/sprite_export/` y los scripts de `ci/` que no necesitan Blender, con pytest y cobertura del 100 %.
- **010b2 (specs/010b2-jugador-piloto/):** generador de Blender de la silueta 1, render por capas con holdout y profundidad, workflow, sincronización, piloto e informe de la puerta de decisión.

**Qué cubre del plan:**
- apartado 3.1, el formato de cada capa (holdout declarado, `depth` por fotograma, fotogramas vacíos, atlas por clip);
- apartado 3.2, la tabla de `sprite_export/` y los scripts `ci/player_plan.py`, `ci/player_manifest.py`, `ci/player_merge.py` y `ci/player_review.py`;
- del apartado 10, los tests de la herramienta.

**Rama:** feat/010b-jugador-herramienta (desde develop).

**Jira:** QUER-45 sigue En curso. Esta parte es sobre todo de QUER-182 y QUER-183 (producción de las capas).

**Límites:**
- No toca Blender ni el arte (010b2), ni `lib/` (010c).
- Sin dependencias nuevas: Pillow 13.0.0 ya está aprobado para láminas y GIF en el CI.
- Se prueba con `tests/fake_renderer.py` y `tests/painted_renderer.py`, que ganan capas, holdout simulado y profundidad. Lo que solo se ve con Blender se comprueba en el CI de la 010b2.
- Venv local en el scratchpad con `requirements-local.txt`; la referencia es el CI (Python 3.13 y numpy 2.3.4).

- [x] **T1. Manifiesto de capa.** RF-5, RF-10, RF-13
  - Hecho cuando:
    - `manifest.py` y `validation.py` aceptan:
      - `layer` (tipo `body|features|outfit|hair|tool` y variante);
      - `holdout` (lista de colecciones);
      - `depth` (bool);
      - `atlas_group` (`model` por defecto, o `clip`);
    - se rechazan, acumulando todos los errores con su código `manifest.*`:
      - un tipo de capa desconocido;
      - una capa de jugador con sombra (RF-10);
      - un holdout en la capa del cuerpo;
      - un `atlas_group` desconocido;
    - los manifiestos de la 006-008 siguen validando sin cambios;
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `layer` es `{kind, variant, silhouette}` (`LayerSpec`): body y features llevan silueta y no variante; outfit y hair, las dos; tool, solo variante (es igual en las dos siluetas). Códigos nuevos: `manifest.unknown_layer_kind`, `manifest.layer_not_player`, `manifest.layer_shadow` (sin `shadow: false` explícito, porque por defecto es true), `manifest.holdout_on_body` y `manifest.unknown_atlas_group`. `holdout` es una lista no vacía de colecciones distintas que no incluye la del modelo; `holdout`, `depth` y `atlas_group` valen también sin `layer`. Los campos nuevos de `Manifest` tienen valor por defecto, así que nada de lo anterior cambia. El LEEME se actualiza en T10. 1297 tests, cobertura 100 %.

- [x] **T2. Atlas por clip, profundidad y fotogramas vacíos en la salida.** RF-5, RF-13
  - Hecho cuando:
    - `naming.py` forma `<modelo>_<animación>_<dirección>_body_NN` con `atlas_group: clip`, y el límite de 99 atlas se aplica por grupo;
    - `pipeline.py` empaqueta cada clip por separado;
    - `atlas_json.py` escribe `depth` (tiles, 3 decimales) a nivel de fotograma y `"body": {"empty": true}` en un fotograma sin píxeles, igual que lo lee `SpriteSheetParser` (010a T5);
    - `exported.py` lee los dos campos;
    - `Renderer.render` puede devolver la profundidad de cada fotograma; `FakeRenderer` la simula;
    - un modelo sin `depth` ni capas da el mismo JSON y los mismos bytes que antes (RNF-4);
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `naming.clip_atlas_name`/`clip_atlas_image_filename`; `RenderedPaths.depth` (opcional) y `FakeRenderer(depth=función del plan)`; con `depth` en el manifiesto, una profundidad ausente es `render.missing_depth` y una que no es un número finito `render.invalid_depth`. El cuerpo vacío solo se admite en capas que pueden no verse (rasgos, pelo, herramienta; `ModelInfo.empty_body`); en el cuerpo, la ropa y cualquier otro modelo sigue siendo `trim.empty_body`. Un clip con todos sus fotogramas vacíos no tiene atlas. Con `atlas_group: clip`, el límite de atlas se aplica por clip y el error nombra la animación y la dirección. `ExportedModel.depth(...)`. 1318 tests, cobertura 100 %.

- [x] **T3. Rampa en Python.** RF-14
  - Hecho cuando:
    - `ramp.py` implementa `color_at(l, colors)` con la regla de `RampSampler`;
    - coincide con los 144 casos de `test/fixtures/player/ramp_vector.json` (el mismo archivo que usa Dart);
    - cubre los extremos 0 y 1 y la luminancia fuera de rango;
    - tiñe una imagen gris premultiplicada como lo hará el shader (alfa 0 queda transparente);
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `sprite_export/ramp.py` con `color_at(l, colors)` (sin redondear, igual que Dart con tolerancia 1e-9 en los 144 casos) y `tint(image, colors)`. La herramienta trabaja con alfa directo: `tint` toma el gris del píxel como luminancia, que es lo que el shader obtiene con rojo / alfa de un píxel premultiplicado; redondea al entero más cercano y deja (0, 0, 0, 0) donde el alfa es 0. Una rampa de menos de 2 colores, un color fuera de 0-255 o una luminancia que no es un número dan `ramp.invalid`. Los tests leen el vector de `test/fixtures/player/` (el trabajo `sprites-tools` del CI se ejecuta siempre). 1337 tests, cobertura 100 %.

- [x] **T4. Coherencia entre capas.** RF-9
  - Hecho cuando:
    - `layers.py` compara varias capas exportadas (`ExportedModel`) por animación y dirección: número de fotogramas, duración, pivote y lienzo;
    - una herramienta solo se compara en sus animaciones;
    - cada incoherencia sale por separado y nombra la capa, la animación, la dirección y el campo;
    - hay un test por cada tipo de incoherencia;
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `sprite_export/layers.py` con `LayerExport(name, kind, model)`, `check_layers(layers) → list[Incoherence]` y `coherence_result(layers) → CheckResult("layer_coherence", valor = nº de incoherencias, límite 0)`. La referencia es el cuerpo; sin él, la primera capa completa; con solo herramientas, la primera. «Misma duración» = mismos fps, mismo bucle y mismo número de fotogramas. Campos: `canvas`, `fps`, `animation` (falta o sobra), `loop`, `direction`, `frames` y `pivot` (con el índice del primer fotograma distinto de cada dirección; tolerancia 1e-6; los fotogramas vacíos no se comparan). `ExportedModel` gana `fps`, `loops`, `animation_directions` e `is_empty`. 1354 tests, cobertura 100 %.

- [x] **T5. Composición neutra y comparación con la referencia.** RF-13, RF-15
  - Hecho cuando:
    - `compose.py`:
      - devuelve cada capa de un fotograma a su sitio en el lienzo;
      - la ordena con la misma regla que `LayerOrder` (cuerpo primero, luego profundidad descendente, empates rasgos < ropa < pelo < herramienta, vacíos fuera);
      - compone con «over» premultiplicado;
      - opcionalmente tiñe cuerpo y pelo con `ramp.py` para las láminas;
    - `reference.py` mide solo donde el alfa es mayor que 0 y da la diferencia media y el porcentaje de píxeles con diferencia mayor de 24/255;
    - con imágenes sintéticas: pasa; falla por la media (> 2/255); falla por el 1 %; el orden por profundidad cambia el resultado;
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `sprite_export/compose.py` con `Piece(kind, image, depth)`, `order` (mismo comparador que `LayerOrder`, con `cmp_to_key`), `compose(pieces, ramps=, shape=)` en flotante premultiplicado, `pieces_of` y `compose_layers` sobre `LayerExport`. `sprite_export/reference.py` con `compare(composed, reference, thresholds) → CheckResult("reference", valor = diferencia media)`. Decisiones de la medida: se mide donde alguna de las dos imágenes tiene alfa > 0 (si falta una capa, cuenta), sobre píxeles premultiplicados (un píxel casi transparente no pesa como uno opaco), y la diferencia de un píxel es la mayor de sus 4 canales, en niveles de 0 a 255. Umbrales nuevos en `export_config.json` (`quality.reference_mean_max` 2, `reference_far_level` 24, `reference_far_max_fraction` 0,01) y en `QualityConfig`. 1386 tests, cobertura 100 %.

- [x] **T6. Comprobaciones por capa.** RF-7, RF-8, RF-20
  - Hecho cuando:
    - `quality.py` y `vertical.py` (D-9):
      - dan bloques lisos y contorno como «no aplica» (OK, con el motivo) si la capa no tiene ningún bloque opaco de 16 px;
      - admiten fotogramas vacíos solo en rasgos, pelo y herramientas, y los rechazan en el cuerpo y la ropa;
    - `model_measure.player_layer_checks`:
      - altura de coronilla a suela sin pelo, en reposo, dirección s y fotograma 0: 2 tiles ± 5 % (bloquea);
      - proporción de 7 cabezas (solo informa);
      - zancada de walk, run y walk-tired ± 10 % frente a 1,6, 3,5 y 0,96 tiles/s, leídas de `controls_rules.json`;
    - los umbrales nuevos van en `export_config.json` (`quality`) y `config.py`;
    - las comprobaciones del perro, la gallina y el jugador de prueba no cambian;
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `vertical.check_export(..., layer_kind=)`: con capa, los fotogramas vacíos no se miden (ni pivote) y la comprobación nueva `empty_frames` los cuenta (OK en rasgos, pelo y herramienta; límite 0 en cuerpo y ropa); bloques lisos y contorno son «no aplica» (OK, con el número de fotogramas en los detalles) en un fotograma sin bloques opacos de la rejilla (`quality.has_opaque_block`). Sin `layer_kind` todo sigue igual. `model_measure`: `player_stride_targets(controls_rules)` (walk, run y walk-tired), `player_layer_measures(points, floor)` con los marcadores `crown` (coronilla, sin pelo) y `chin` → altura y cabezas, y `player_layer_checks(measures, offset, leg_speeds, targets, config)` → `player_height` (bloquea, `player_height_tiles` [1,9, 2,1]), `player_heads` (siempre OK, solo informa), `origin_offset` y `<animación>_stride` (± 10 %; si falta una, falla). Umbral nuevo `quality.player_heads` 7. Las medidas en Blender las hace la 010b2 (T1-T2). `PaintedRenderer` gana `empty` y `depth`. 1414 tests, cobertura 100 %.

- [x] **T7. Índice del arte.** RF-3
  - Hecho cuando:
    - `player_index.py` genera `player_art_index.json` (`{"fps": 12, "models": {modelo: {animación: {dirección: fotogramas}}}}`) a partir de los JSON de las capas de una carpeta;
    - lo valida contra `assets/data/player_catalog.json` con las mismas reglas que `PlayerCatalogSource` (010a T4) y dice qué falta;
    - un índice parcial (el del piloto) se genera igual, con el aviso de lo que falta;
    - un JSON real generado por el test pasa por el lector de Dart: un test de `test/design_data/` lee un índice de ejemplo escrito por Python;
    - pytest en verde con cobertura del 100 %.
  - Nota (12 dic 2026): `sprite_export/player_index.py`: `parse_catalog`/`load_catalog` (mismas reglas que `PlayerCatalogSource`: cuentas del GDD, ids sin repetir, 18 animaciones, segundos × fps entero con tolerancia 0,06, una vez = 0,6-1,2 s, herramientas del catálogo; todos los problemas juntos con su campo), `required_layers` (52 capas; una herramienta solo con sus animaciones), `collect_documents(carpeta)` (recorre los JSON de modelo; modelo repetido = error), `build_index` → `IndexResult(index, problems, warnings)` (parcial = se escribe igual con «falta la capa…», «falta idle en la dirección se», «tiene 7 fotogramas y el catálogo dice 8»; capas o animaciones ajenas = aviso), `dumps`, `summary` y `python -m sprite_export.player_index --exports --catalog --out [--strict]` (strict: parcial = código 1). Ejemplo completo en `test/fixtures/player/player_art_index.json` (133 KB), que un test de pytest obliga a ser igual a lo que escribe la herramienta y que `test/design_data/player_art_index_sample_test.dart` pasa por `PlayerCatalogSource`. 1467 tests, cobertura 100 %.

- [x] **T8. Láminas y GIF del jugador.** RF-12
  - Hecho cuando:
    - `player_sheets.py` hace:
      - la lámina de peinados × colores, la de conjuntos y la de tonos, sobre las siluetas que haya;
      - la lámina de cada capa con todas sus animaciones en 8 direcciones;
      - el GIF del aspecto por defecto en s y ne, con `gifs.py`;
    - las láminas componen con `compose.py` y tiñen con `ramp.py`;
    - con capas o variantes ausentes (piloto) se hace lo que se pueda y se dice qué falta;
    - los tests comprueban dimensiones, número de celdas y que dos ejecuciones dan los mismos bytes;
    - pytest en verde con cobertura del 100 %.
  - Nota (14 dic 2026): `sprite_export/player_sheets.py`: `read_options(catálogo)` (rampas y aspecto por defecto), `review(capas por modelo, catálogo, opciones)` → `Review(images, gifs, missing)` y `write_review(review, carpeta)`. Láminas `hairstyles_sheet.png` (8 peinados × 6 colores × siluetas, con el conjunto 1), `outfits_sheet.png` (12 conjuntos × siluetas, peinado 1), `skin_tones_sheet.png` (6 tonos × siluetas) y `<modelo>_sheet.png` por capa (animaciones × 8 direcciones); GIF `player_default_<animación>_<s|ne>.gif` del aspecto por defecto (con su herramienta en las animaciones que la usan). Celdas de 320 × 400 px recortadas alrededor del pivote (el lienzo de 1024 las haría enormes; cada capa se recorta antes de componer). Con capas o direcciones ausentes se hace lo que se pueda y `missing` lo dice (ordenado, sin repetir). Dos ejecuciones dan los mismos bytes. Los tests usan capas falsas con la interfaz de `ExportedModel`; la suite de `player_sheets` tarda ~70 s.

- [x] **T9. Plan de la matriz y manifiestos por trozo.** RF-11, RNF-3
  - Hecho cuando:
    - `ci/player_plan.py`:
      - lee la lista de las capas de `player_catalog.json`;
      - a partir de los archivos cambiados, elige las capas: `models/player/outfits/<id>.py` → `outfit-<id>-s1` y `-s2`; un cambio común (armazón, animaciones, marcha, materiales, layout, build o catálogo) → todas;
      - reparte cada capa en trozos de animaciones de ≤ 60 min estimados (fotogramas × segundos por render de `export_config.json`);
      - escribe la matriz en JSON, separada por tipo para no pasar de 256 trabajos por matriz;
      - admite un filtro de capas y animaciones para el piloto;
    - `ci/player_manifest.py` escribe el manifiesto de una capa y un trozo, con holdout del cuerpo en las demás capas, `depth`, `atlas_group: clip` y sin sombra;
    - pytest en verde con cobertura del 100 %.
  - Nota (14 dic 2026): `ci/player_plan.py` (`layers_for_changes`, `split_layer`, `filter_layers`, `build_plan`, `PlanConfig`; CLI `--catalog --config (--changed-files | --all) [--layers patrones] [--animations] [--out]`) escribe `{layers, matrices{tipo:{include:[{layer, model, kind, chunk, chunks, animations (lista con comas), name, minutes}]}}, jobs, estimated_minutes, empty, warnings}`; un cambio en `models/player/{outfits,hair,tools}/<id>.py` toca solo sus capas, uno común (`models/player/*`, `models/common`, `sprite_export` salvo comprobación/láminas/revisión, `blender_*`, `export_sprites.py`, config, catálogo, `controls_rules.json`, el workflow) todas; trozos con presupuesto `job_minutes - setup_minutes` (50); una animación que no cabe va sola con aviso; más de `max_jobs_per_matrix` por tipo es error. Bloque nuevo `player_plan` en `export_config.json` (12 s por render, 60 min, 10 min de arranque, 256 trabajos; la 010b2 lo ajustará con el piloto; no lo lee `config.py`, lo valida el plan). `ci/player_manifest.py` (`build_manifest_data`, CLI `--catalog --layer --animations --out`): colección = nombre del modelo en `generated/player.blend`, armazón `PlayerRig`, lienzo 1024, sin sombra, `depth`, `atlas_group: clip`, holdout del cuerpo de su silueta (la herramienta, el de s1), origen a 24 fps (bucle 1…s×24; una vez 1…s×24+1). La 010b2 construye la escena con esas convenciones. `player_index.layer_id` y `find_layer`. Todos los manifiestos de las 52 capas pasan `validate_manifest_data`.

- [x] **T10. Unión de trozos y revisión.** RF-9, RF-11, RF-12, RF-15
  - Hecho cuando:
    - `ci/player_merge.py` une los trozos de cada capa en un JSON y sus atlas, y falla si falta un trozo o se repite una animación;
    - `ci/player_review.py`:
      - toma las capas cambiadas de los artefactos y las demás de `assets/player`;
      - pasa la coherencia (T4) y la referencia (T5) de las muestras que usan alguna capa cambiada;
      - genera láminas, GIF e índice;
      - escribe un resumen Markdown con cada `CHECK nombre: OK|FAIL valor / límite`;
      - sale con 1 si algo que bloquea falla, pero deja todo escrito;
    - `LEEME.md` describe el contrato de las capas y los scripts nuevos, y `tests/test_leeme.py` sigue en verde;
    - pytest en verde con cobertura del 100 %.
  - Nota (14 dic 2026): `ci/player_merge.py` (`merge(plan, trozos, salida)`; CLI `--plan --chunks --out`): cada trabajo del plan dejó su export en `<trozos>/<nombre del trabajo>/`; salida plana (`<modelo>.json` + atlas, como `assets/player`); errores `player_merge.{missing_chunk, wrong_model, repeated_animation, chunk_mismatch, header_mismatch, repeated_atlas, missing_atlas, invalid_chunk}`. `ExportedModel(carpeta, json_name=…)` lee una carpeta con varios modelos (sin registro). `ci/player_review.py` (CLI `--catalog --changed --base [--all] [--references] --out [--print-samples]`): capas de `--changed` y, si no, de `--base`; `layer_coherence` (RF-9) de las cambiadas contra el cuerpo de su silueta (la herramienta, contra s1); `reference[reference-N]` (RF-15) solo de las muestras que usan alguna capa cambiada (aspecto por defecto + 2 sorteados con semilla 2010; la herramienta de cada animación es la primera de su lista; solo animaciones del render de referencia y direcciones s y ne; sin referencias, faltan capas o no hay cambios = nota, no fallo; muestra sin su referencia = FAIL); escribe `sheets/` (láminas y GIF), `player_art_index.json` y `summary.md` aunque algo falle y sale con 1. La 010b2 debe dejar las referencias en `references/reference-<n>/` (un export con registro, que contenga el aspecto compuesto en grises) y usar `--print-samples` para saber los aspectos. LEEME con la sección «El jugador por capas» y un test que la une al código. Las comprobaciones de imagen por capa (T6) las pasa el trabajo de exportación de cada trozo (010b2), no la revisión.

## Revisión (14 dic 2026)
- 1.ª pasada del reviewer: CAMBIOS PEDIDOS. Arreglado: (1) `player_plan` trata `escena_plantilla.blend`, `ci/player_manifest.py` y `requirements-ci.txt` como cambios comunes, y un archivo de `outfits/`, `hair/` o `tools/` que no es una variante del catálogo exporta todas las capas (con aviso); (2) `reference[...]` falla si la referencia no tiene alguna animación del cuerpo en s o ne o si no se mide ningún fotograma; (3) `empty_frames` falla en una capa que puede ocultarse pero tiene todos sus fotogramas vacíos. 1609 tests, cobertura 100 %.
- Opcionales sin hacer: problemas del índice solo como nota (decidir `--strict` en la 010d); sin `--references` RF-15 es solo una nota; cuerpo cambiado y demás capas de `--base` no se comparan con el cuerpo nuevo (el plan exporta todo en ese caso); `ramp.py` admite 2 colores y Dart exige 3-5; `_NOT_RENDER` incluye `quality`, `vertical` y `model_measure`; «no aplica» de bloques lisos y contorno vale también para cuerpo y ropa.
