# Tareas 010b2 — Jugador por capas: Blender, workflow y piloto
Estado: aprobado (12 dic 2026)

Hija de specs/jugador/: la spec y el plan maestros se aprobaron el 12 dic 2026. Los RF, RNF y decisiones (D-n) son los de la maestra y no se copian aquí. Es la segunda mitad de la 010b del plan (ver specs/010b-jugador-herramienta/tasks.md) y empieza cuando la 010b esté mergeada.

**Qué cubre del plan:**
- apartado 3.1 en Blender: generador por silueta, holdout del cuerpo, profundidad por fotograma;
- apartado 3.2: `models/player/` solo con las piezas del piloto, el workflow `sprites-export-player.yml` y `tool/sync_player_art.sh`;
- apartado 9: piloto y puerta de decisión.

**Piloto (plan, apartado 9):** silueta 1; cuerpo, rasgos, `workwear`, `short` y `hoe`; reposo, caminar, correr y cavar; 3 aspectos de referencia reducidos.

**Rama:** feat/010b2-jugador-piloto (desde develop).

**Jira:** QUER-45 sigue En curso (QUER-182 y QUER-183).

**Límites:**
- No toca `lib/` (010c). El arte del piloto NO se versiona (D-2): las rondas usan artefactos del CI; `sync_player_art.sh` solo se prueba en local.
- Sin acciones ni dependencias nuevas: se usan las ya aprobadas (Blender 5.3.0, Pillow 13.0.0, actions/cache, setup-python, upload-artifact).
- Nadie tiene Blender en local: lo que dependa de Blender se comprueba en el CI de la PR, como en la 007.
- La revisión de arte del piloto no cuenta como ronda del catálogo (RNF-6); confirmarlo con el dueño del producto en T9.

**Aviso para la puerta de decisión.** El tiempo de hornear los residentes (RF-25) necesita el horneado del juego, que es de la 010c. El informe de la 010b2 lo deja pendiente y la 010c lo mide con el arte del piloto. La decisión se toma con los dos datos y antes de la 010d.

- [x] **T1. Escena del jugador: silueta 1, cuerpo y rasgos.** RF-5, RF-6, RF-7
  - Hecho cuando:
    - `models/player/{layout,anatomy,materials,build}.py` construyen el .blend de la silueta 1 con las colecciones `Body` y `Features`;
    - la piel va en gris con el rango de luminancia completo (RF-6) y los rasgos con su color final;
    - `models/player/layers.py` lee la lista de capas de `assets/data/player_catalog.json` (única fuente de ids, duraciones y herramientas) y admite el filtro del piloto;
    - los números puros (`layout.py`, `layers.py`) tienen tests de pytest;
    - en el CI de la PR, `model_checks` da la altura de 2 tiles ± 5 % (RF-7).
  - Nota (14 dic 2026): hecho en local; las comprobaciones de Blender se ven en el CI de la PR (job `scene` de `sprites-export-player.yml`, que las siguientes tareas ampliarán). Cambio respecto a la 010b T9: hay **un `.blend` por silueta** (`generated/player-s1.blend`; la herramienta va en el de s1) y las colecciones se llaman `Body`, `Features`, `Outfit_<id>`, `Hair_<id>`, `Tool_<id>` (sin silueta; `player_index.collection_name`), con holdout `Body`; `ci/player_manifest.py`, sus tests y el LEEME se han ajustado. `models/player/{layout,layers,materials,anatomy,build}.py`: cuerpo desnudo de 16 piezas en grises (`SKIN_LIGHT` 0,9 y `SKIN_DARK` 0,03, rango ≥ 0,8), rasgos (ojos y boca) en su color, marcadores `Crown` (coronilla, 2,0 tiles) y `Chin` (cabeza = 1/7), `layers.py` con el piloto (`PILOT_LAYERS`, `PILOT_ANIMATIONS`). `model_checks.py` es de un modelo con manifiesto estático, así que las del jugador son `ci/player_checks.py`: `player_height` (2 ± 5 %), `player_heads` (informa), `origin_offset`, `skin_grey` (nueva en `model_measure.grey_check`), `features`, `same_geometry` y `same_materials`. `sprites-export.yml` excluye `models/player/`.

- [x] **T2. Armazón y animaciones del piloto.** RF-5, RF-20
  - Hecho cuando:
    - `models/player/{rig,gait}.py` y `models/player/animations/` dan reposo, caminar, correr, caminar sin energía y cavar, con las duraciones de `player_catalog.json`;
    - caminar sin energía se incluye aunque no sea del piloto, porque es residente y su zancada se comprueba (RF-20);
    - en el CI, la zancada de caminar, correr y caminar sin energía cae dentro del ± 10 % y los bucles cierran.
  - Nota (14 dic 2026): hecho en local (1665 tests pytest); las comprobaciones de Blender se ven en el job `scene` de la PR #41. `models/player/{rig,gait}.py` y `animations/__init__.py` (un solo módulo: las animaciones comparten la función de claves): huesos `root`, `body`, `head`, `arm_l/r`, `hand_l/r` (hijos de los brazos; la herramienta irá a `hand_r`) y `leg_l/r`, armazón `PlayerRig` en la colección `Body`; marcadores `Crown` y `Chin` al hueso `head`. Fotogramas de origen del catálogo: reposo 1-24, caminar 1-24, correr 1-16, caminar sin energía 1-32 (1,33 s) y cavar 1-25 (una vez: un fotograma más; empieza y acaba en reposo). Zancada resuelta desde `controls_rules.json` (1,6, 3,5 y 0,96 tiles/s); `ci/player_checks.py` mide duración, cierre (los bucles contra el fotograma siguiente al último; cavar contra su último) y zancada de los tres andares muestreando dos bucles.

- [x] **T3. Conjunto, peinado y herramienta del piloto.** RF-5, RF-6
  - Hecho cuando:
    - `models/player/outfits/workwear.py` (colección `Outfit_workwear`), `models/player/hair/short.py` (`Hair_short`, partículas de `common/fur.py`, en gris) y `models/player/tools/hoe.py` (`Tool_hoe`, emparentada a `hand_r`) existen;
    - en el CI, las comprobaciones `same_*` confirman que la geometría, el pelo y los materiales son deterministas (RNF-4).
  - Nota (14 dic 2026): hecho (1671 tests pytest; job `scene` en verde: `layers` 5/5, `same_geometry`, `same_fur` y `same_materials` OK). Los números van en `layout.py` (conjunto: camisa, pantalón y botas como las piezas del cuerpo algo más gruesas, 1,4 cm, en su color final; peinado: casquete `Scalp` con 2400 hebras en grises, semilla 1301; azada: mango y hoja) y los módulos de Blender en `outfits/workwear.py`, `hair/short.py` y `tools/hoe.py`. La azada sigue el hueso `hand_r` con pesos rígidos (como el resto de piezas), no con un parentesco de hueso. `ci/player_checks.py` ahora huellea las cinco colecciones y añade `layers` y `same_fur`.

- [x] **T4. Render por capas: holdout y profundidad.** RF-13
  - Hecho cuando:
    - `blender_scene.py` y `blender_render.py` renderizan una capa con su colección visible y el cuerpo como holdout en las capas que no son el cuerpo;
    - exportan la profundidad de cada fotograma (distancia a la cámara del centro de la caja de los objetos evaluados, en tiles);
    - un fotograma sin píxeles sale vacío;
    - una comprobación en `ci/scene_checks.py` lo verifica en el CI.
  - Nota (14 dic 2026): hecho (1673 tests pytest; `sprites-export` en verde con 5 comprobaciones nuevas en `scene_checks.py`: `holdout-flags`, `holdout-hides-the-layer` —dentro del cuerpo 0 px, fuera 1863 px, sin holdout 12054 px—, `layer-origin-is-the-body-base`, `depth-along-the-camera` —acercar la capa un tile resta exactamente 1,000— y `holdout-missing`). `ModelScene` añade al modelo las colecciones de `holdout` del manifiesto (mismo `libraries.load`, así el armazón se comparte), las marca con `layer_collection.holdout`, mide el origen sobre el holdout (una capa no está centrada en su base) y `depth()` da la distancia a la cámara, a lo largo de su eje, del centro de la caja de los objetos de la capa sola; `BlenderRenderer.render` la entrega en `RenderedPaths.depth` si el manifiesto pide `depth`. Errores nuevos: `scene.holdout_missing` y `scene.holdout_needs_collection`. Un fotograma sin píxeles sale con el cuerpo vacío (lo recoge el pipeline de la 010b T2). Trampa: con lienzo 128 la cámara abarca 4 veces menos tiles (mismos píxeles por tile): la primera prueba pasaba en vacío; la comprobación usa el lienzo de la plantilla.

- [x] **T5. Workflow del jugador.** RF-11, RNF-3
  - Hecho cuando:
    - `.github/workflows/sprites-export-player.yml` tiene `plan`, `export-*` (matrices por tipo, timeout 60 min, `--keep-raw`), `reference`, `merge` y `review`, con las acciones ya aprobadas;
    - `sprites-export.yml` y `sprites-export-vertical.yml` excluyen `models/player/`;
    - los tests de workflow de pytest (como los de la 007) comprueban los trabajos, los triggers y las exclusiones;
    - la primera ejecución en la PR exporta las 5 capas del piloto.
  - Nota (14 dic 2026): hecho; ejecución 49277104211 de la PR #41 en verde (13 trozos en paralelo, `merge` 24 s, `review` 55 s: `layer_coherence` OK; 1695 tests pytest). `sprites-export-player.yml` tiene `scene` (sube `player-blend`), `plan` (filtra al piloto con `PILOT_LAYERS`/`PILOT_ANIMATIONS`; por mano admite patrones o `all`; el resumen muestra el plan y sus avisos), `export-body|features|outfit|hair|tool` (matriz + `sprites-export-player-layer.yml`, reutilizable, 60 min, `--keep-raw`, `vertical_checks`), `reference` (de momento solo lista las muestras: lo renderiza la T6), `merge` y `review`. Sin acciones nuevas: los artefactos de la misma ejecución se bajan con `gh run download` (permiso `actions: read`). Hallazgos: (1) `ci/vertical_checks.py` no pasaba el tipo de capa, así que fallaba con fotogramas vacíos; `ExportedModel.pivot` y `body_width` de un fotograma vacío dan el centro del lienzo y 0. (2) `dark_outline` del conjunto sale al 12,8 % frente al 10 % de los animales: el usuario aprobó un límite propio para capas, `quality.layer_outline_max_fraction` 0,15 (revisar con las láminas en la T9). Sin `--base` (el arte no está versionado, D-2) `review` solo comprueba coherencia; RF-15 espera a la T6.

- [x] **T6. Referencia del piloto.** RF-15
  - Hecho cuando:
    - el trabajo `reference` renderiza los aspectos de referencia reducidos de una pieza que el piloto puede construir (1: el aspecto por defecto; los otros dos necesitan capas que solo existen en la 010d y se comprueban allí);
    - `review` compara la composición neutra con la referencia y la comprobación sale en verde (media ≤ 2/255 y ≤ 1 % > 24/255);
    - las láminas, el GIF y el índice parcial quedan como artefactos.

  - Nota (14 dic 2026): hecho; ejecución 49306898011 de la PR #41 en verde. `reference[reference-0]` OK: media 1,424/255 frente al límite de 2 (composición neutra por profundidad frente al render de una pieza). Solo se renderiza el aspecto por defecto (s1, short, workwear): reference-1 y reference-2 necesitan capas fuera del piloto (festive, braid) y salen como nota, no como error; el piloto mide 1 aspecto y no 3. Nuevo: campo `only_directions` del manifiesto (referencias solo en s y ne), `ci/player_reference.py` (plan y manifiesto), `ci/player_reference_scene.py` (Blender: colección Reference, azada visible solo en `dig` con un driver), job `export-reference`, `merge` junta las referencias (`player-reference`) y `review --references`. Una referencia lleva una sola herramienta (las animaciones con otra se omiten con aviso). 1710 tests pytest.
- [x] **T7. Sincronización del arte.** RF-28
  - Hecho cuando:
    - `tool/sync_player_art.sh` baja los artefactos de una ejecución a `assets/player/`, escribe el índice y anota la procedencia, como `sync_sprites.sh`;
    - tiene tests en `test/tool/`, como los de `sync_sprites.sh`;
    - probado en local con la ejecución del piloto, sin versionar el arte (D-2).

  - Nota (14 dic 2026): hecho. `tool/sync_player_art.sh [--run id] [--dest carpeta]` baja `player-art` (JSON y atlas planos) y `player-review` (índice `player_art_index.json`) de la última ejecución con éxito de `sprites-export-player.yml` en develop (o de `--run`), sustituye los `*.json` y `*.png` del destino y escribe PROVENANCE.md (ejecución, commit, fecha, Blender, velocidades andar/cansado/correr, nº de capas). Nada cambia si falla una descarga o falta JSON, atlas o índice. 11 tests en `test/tool/sync_player_art_test.dart` (gh simulado, como `sync_sprites.sh`). Probado con la ejecución 49306898011 del piloto en una carpeta temporal: 5 capas, 170 archivos, 26 MB, Blender 5.3.0, velocidades 1,6/0,96/3,5. `assets/player/` NO se ha creado ni versionado (D-2): la ruta por defecto no está en `.gitignore`, así que quien la ejecute sin `--dest` debe no añadirla a git.
- [x] **T8. Mediciones del piloto.** RNF-1, RNF-3, D-2
  - Hecho cuando se ha medido:
    - el área por fotograma de cada capa y la memoria estimada de los residentes y del pico (RNF-1);
    - los segundos por render de cada capa con 48 y 24 muestras, con y sin recuadro (RNF-3);
    - los KB por fotograma en PNG, WebP sin pérdida y WebP con pérdida (q 90), y RF-15 sobre los WebP (D-2);
    - la extrapolación al catálogo completo: horas de ejecutor, horas de reloj con 20 trabajos en paralelo y tamaño de la app.

  - Nota (14 dic 2026): hecho; resultados completos en `specs/010b2-jugador-piloto/mediciones.md` (base de T9). Área, memoria y peso salen de los artefactos de la ejecución 49306898011; los tiempos, de `ci/timing_player.py` + `sprites-export-player-timing.yml` (ejecución 49321790869; workflow aparte, solo a mano o si cambian sus archivos). Resumen: memoria ≈ 37,5 MiB de residentes (42,1 con caminar sin energía) y ≈ 50 MiB de pico estimado (el transitorio de ≈ 6 MiB es del plan, no medido); PNG 24,6 MiB el piloto y ≈ 1,03 GiB el catálogo, WebP sin pérdida −31 % (RF-15 idéntico, 1,424), WebP con pérdida −69 a −79 % pero RF-15 FALLA incluso con q98 (2,32 > 2); 48 → 24 muestras ahorra solo ≈ 14 %, el recuadro con margen de 64 px ahorra 83-97 % (diferencia media ≤ 0,08/255); catálogo ≈ 267 h de ejecutor (≈ 13 h de reloj con 20 trabajos) hoy, ≈ 34 h (≈ 2 h) con recuadro, que no está implementado. Sin medir: el horneado en el emulador y el móvil (RF-25, 010c).
- [x] **T9. Informe del piloto y puerta de decisión.** RNF-3, RNF-6
  - Hecho cuando:
    - `docs/piloto-jugador.md` recoge las mediciones de T8 con sus opciones, y el horneado (RF-25) como pendiente de la 010c;
    - el dueño del producto ha revisado las láminas y el GIF del piloto;
    - el informe se le presenta para decidir el formato, la escala (si no cabe en 64 MB) y cuánto CI acepta por catálogo;
    - se anota la decisión (o que queda pendiente de la 010c) en la spec o el plan maestro con /sdd-change si cambia algo.
  - Nota (14 dic 2026): hecho. `docs/piloto-jugador.md` recoge las mediciones y las opciones; el horneado (RF-25) queda para la 010c. El dueño del producto vio los GIF del aspecto por defecto y decidió: arte del piloto válido; WebP sin pérdida como formato (reparto en paquetes de activos en otra spec, más adelante); render por recuadro antes de producir el catálogo. La decisión está en el plan maestro (`specs/jugador/plan.md`, antes de D-2), sin cambiar la spec: ningún RF cambia. **Punto abierto:** confirmar con él que la revisión del piloto no cuenta como ronda del catálogo (RNF-6); se pregunta de nuevo al empezar la 010d. Pendiente para 010d: tarea del render por recuadro y paso a WebP en la herramienta (`player_merge` y `sync_player_art.sh`) y en `PlayerArtSource`.
