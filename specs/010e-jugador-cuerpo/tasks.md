# Tareas 010e — Jugador por capas: cuerpo, rasgos y las 18 animaciones
Estado: aprobado (15 dic 2026)

Hija de specs/jugador/ (spec y plan aprobados el 12 dic 2026; orden cambiado el 15 dic: 010d → **010e** → 010f → 010g → 010c). Los RF, RNF y D-n son los de la maestra y no se copian aquí. Es la primera fase con arte real del catálogo.

**Qué cubre del plan:**
- apartado 3.1: la silueta 2 (cuerpo y rasgos) y las 18 animaciones del cuerpo y los rasgos en las 2 siluetas;
- apartado 6.1: duraciones a 12 fps (ya están en `player_catalog.json`);
- RF-5, RF-6, RF-7, RF-8, RF-9, RF-20 y RNF-3, RNF-4, RNF-6.

**Qué NO cubre:** conjuntos (010f), peinados y herramientas (010g), el juego (010c). Los gestos con herramienta (cavar, regar, cosechar, recoger, ordeñar, esquilar, cepillar) se animan con las manos vacías en la posición de agarre de la mano derecha (`hand_r`): la herramienta se emparenta a esa mano en la 010g.

**Rama:** feat/010e-jugador-cuerpo (desde develop). **Jira:** QUER-45 sigue En curso (182-184 sin mover).

**Decisión del dueño del producto (15 dic 2026):** la silueta 2 es una complexión **más esbelta** que la 1: hombros y caderas más estrechos y extremidades algo más finas; las dos miden 2 tiles de alto.

**Límites:**
- Sin dependencias ni acciones nuevas. No toca `lib/` ni `core/`.
- El arte NO se versiona (D-2): se versionará en la 010g con el catálogo completo. Las rondas usan artefactos del CI y las láminas/GIF de RF-12.
- **Rondas de revisión de arte (RNF-6):** máximo 3 en total para 010e, 010f y 010g. La revisión de T6 es la ronda 1; antes de cada ronda se enseñan las láminas y el usuario las aprueba o pide retoques.
- Nadie tiene Blender en local: lo que dependa de Blender se comprueba en el CI de la PR (jobs `scene` y de exportación).
- Cada render pasa por el recuadro (010d): si un gesto saca el dibujo del recuadro (dormido, agachado), el export falla con `render.box_clipped` y se sube `render.box_margin_px` o se revisa la pose.

**Coste previsto (RNF-3):** 230 fotogramas por dirección × 8 direcciones = 1840 renders por capa; con 4 capas (cuerpo y rasgos × 2 siluetas) ≈ 7360 renders ≈ 6 h de ejecutor en trabajos de ≤ 60 min.

- [x] **T1. Silueta 2: números y generador por silueta.** RF-5, RF-6, RF-7
  - Hecho cuando:
    - `models/player/layout.py` guarda los números por silueta (`SILHOUETTES = {"s1": …, "s2": …}`): la 2, más esbelta que la 1 con la misma altura de 2 tiles y 7 cabezas, grises de piel y colores de rasgos iguales;
    - `anatomy.py`, `build.py` y `materials.py` construyen la silueta que se pida y `generated/player-s2.blend` con las colecciones `Body` y `Features` y las mismas partes con los mismos nombres que la 1;
    - tests de pytest de los números (altura 2 ± 5 %, anchos de s2 menores que los de s1, mismas piezas y marcadores, grises con rango ≥ `GREY_RANGE_MIN`);
    - en el CI (job `scene`): altura 2 ± 5 % y `same_geometry`/`same_materials` en las dos siluetas.
  - Nota (15 dic 2026): hecho (pytest en local, CI de la PR #44: job `scene` en verde, ejecución 49535523588). `layout.py` guarda los anchos por silueta (`Silhouette`, `SILHOUETTES`, `body_of`, `blend_name`): s2 = torso 0,165×0,10 frente a 0,20×0,115, cadera 0,145 frente a 0,18, brazos a ±0,215 frente a ±0,25, piernas a ±0,08 frente a ±0,095 y extremidades ≈ 15 % más finas; misma altura, cabeza, longitud de piernas y colores. La silueta 1 no cambió (test con la huella de todas sus piezas). `build.py` escribe `player-s1.blend` y `player-s2.blend` (la 2 solo con cuerpo, rasgos, armazón y animaciones; ropa, pelo y herramientas llegan en 010f/g). `ci/player_checks.py --silhouette` y el workflow los pasa en las dos: altura 2, 7 cabezas, origen 0, `same_*` OK. Como el armazón y las piernas son idénticas, la zancada de s2 ya sale OK (1,6 / 3,431 / 0,96) y los bucles cierran: lo que pedía T2 en la parte de movimiento ya está comprobado; T2 se queda con la exportación del manifiesto de s2 y las comprobaciones de cavar.

- [x] **T2. Armazón y movimiento en la silueta 2.** RF-5, RF-20
  - Hecho cuando:
    - el armazón `PlayerRig` de s2 tiene los mismos huesos y las proporciones de su silueta, y reposo, caminar, correr, caminar sin energía y cavar funcionan sobre ella;
    - la zancada de caminar (1,6), correr (3,43) y caminar sin energía (0,96 tiles/s) cae dentro del ± 10 % en las dos siluetas y los bucles cierran (`ci/player_checks.py` recorre los dos .blend);
    - tests de pytest de las tablas de zancada por silueta.
  - Nota (15 dic 2026): hecho. CI de la PR #44, ejecución 49538620885 en verde (scene, plan, 5 trozos de cuerpo/rasgos/ropa/pelo/herramienta, referencia, merge, review). `body-s2` y `features-s2` se exportan con idle, walk, run, walk-tired y dig; el recuadro no corta nada (sin `render.box_clipped`), `layer_coherence` OK y `reference[reference-0]` 1,551/255 (límite 2). La zancada de s2 ya se comprobó en T1; tests de marcha por silueta en `tests/test_player_gait.py`.
- [x] **T3. Tablas de poses de los 13 gestos nuevos (Python puro).** RF-5
  - Hecho cuando:
    - `models/player/poses.py` (o módulo equivalente, números puros) define, para dormir, sembrar, regar, cosechar, recoger, ordeñar, esquilar, cepillar, acariciar, cocinar, comer, hablar y celebrar, los fotogramas clave de tronco, cabeza, brazos, piernas y manos, con la duración y el bucle del catálogo;
    - tests de pytest: cada pose sale de las 18 animaciones del catálogo, los ángulos y alcances están dentro de límites razonables (manos al alcance del cuerpo, pies en el suelo salvo al dormir), los bucles (`sleep`) cierran y los gestos de una vez acaban en una pose que enlaza con reposo;
    - los gestos con herramienta dejan la mano derecha en la posición de agarre que usará la 010g (documentada en el módulo).
  - Nota (15 dic 2026): hecho. `models/player/poses.py`: `Pose` (tronco, caída del cuerpo, cabeza, giro de cabeza, manos, tumbado, salto), `KEYS` con los 13 gestos, `pose_at`, `trunk_pose` (raíz, cuerpo y cabeza) y `arm_targets` en el mismo formato que `gait.py`. Las piernas son rígidas y no flexionan: los gestos bajos inclinan el tronco y bajan el cuerpo (≤ 0,12 tiles). `GRIP` = (−0,28; 0,25) es el agarre de la mano derecha y es la 2.ª clave de los 6 gestos con herramienta. Solo `sleep` (tumbado, bucle) y `celebrate` (salto ≤ 0,14) separan los pies del suelo. El signo del giro de `sleep` sobre la raíz (`LIE`) se verifica en T4 en el CI. 93 tests nuevos (`tests/test_player_poses.py`); suite completa 1886 pasan (los scripts de Blender de `ci/` no se cubren en local).
- [x] **T4. Acciones de los 13 gestos en Blender.** RF-5
  - Hecho cuando:
    - `models/player/animations/` crea las 13 acciones desde las tablas de T3 sobre las dos siluetas, con claves en todos los huesos (ninguna hereda la pose de otra) y la duración exacta del catálogo (fotogramas de origen a 24 fps);
    - en el CI (`ci/player_checks.py`): las 18 acciones existen en las dos siluetas, duración y cierre de bucle OK, y ninguna pierna o brazo atraviesa el suelo (o pie bajo la suela) fuera de `sleep`;
    - el manifiesto (`ci/player_manifest.py`) exporta las 18 animaciones con sus rangos.
  - Nota (15 dic 2026): hecho; job `scene` de la PR #44 en verde (ejecución 49559064935, commit 4032c8b) en las dos siluetas. `layout.ANIMATION_FRAMES/DURATION_SECONDS/LOOPS` tienen ya las 18 animaciones del catálogo; `animations/__init__.py` crea las acciones de los 13 gestos desde `poses.py` con claves en `root`, `body`, `head`, las dos piernas, los dos brazos y las dos manos (piernas quietas). `ci/player_checks.py`: `floor_checks` (ningún hueso baja más de 0,02 tiles bajo el suelo fuera de `sleep`; en `sleep`, la espalda del cuerpo mira abajo ≥ 0,9) y las comprobaciones de duración y cierre ya existentes sobre las 18. Corregido el signo de `LIE`: `trunk_pose` gira la raíz −90° sobre X para tumbarlo boca arriba (CI: `sleep_on_its_back` 1/0,9). El manifiesto exporta las 18 con sus rangos (test con el catálogo real). El filtro de animaciones del workflow sigue en 5 hasta T5.
- [x] **T5. Exportación de cuerpo y rasgos: 4 capas × 18 animaciones.** RF-5, RF-8, RF-9, RNF-3, RNF-4
  - Hecho cuando:
    - el filtro del workflow del jugador (`PILOT_LAYERS`/`PILOT_ANIMATIONS` de `sprites-export-player.yml`, o su sustituto) pasa a `body-s1,body-s2,features-s1,features-s2` con todas las animaciones;
    - en el CI de la PR salen en verde las exportaciones, la coherencia entre capas (RF-9), las comprobaciones de calidad por capa (RF-8; píxeles puros ≤ 5), el recuadro sin recorte (`render.box_clipped`) y la altura (RF-7) en las dos siluetas;
    - dos exportaciones iguales dan los mismos píxeles (RNF-4);
    - se anotan en `specs/010e-jugador-cuerpo/mediciones.md` los tiempos por trabajo y el tamaño de los atlas (WebP) de las 4 capas.
  - Nota (16 dic 2026, tras el reviewer): RNF-4 comprobado comparando dos ejecuciones (49587041618 y 49742384602) con las 17 animaciones que no cambian: datos idénticos; píxeles con ruido del quitaruido entre ejecutores distintos (mediana 1/255, media 0,02/255), 203 de 542 atlas idénticos byte a byte. Detalle en `mediciones.md`.
  - Nota (16 dic 2026): hecho; ejecución 49587041618 de la PR #44 en verde (8 trabajos de exportación, merge y review; ≈ 55 min de reloj). `DEFAULT_LAYERS`/`DEFAULT_ANIMATIONS` (`all`) sustituyen a `PILOT_*` en `sprites-export-player.yml` (el piloto sigue en `layers.py` para sus tests). Dos arreglos por el camino: el salto de `celebrate` ya no mueve la raíz, y los gestos de una vez piden `segundos × 24` fotogramas (antes uno más: el índice avisaba 832 veces). Sin avisos de recuadro ni de coherencia. Mediciones en `mediciones.md`; atlas ≈ 47,6 MiB entre las 4 capas. La referencia RF-15 no se renderiza hasta que haya ropa y pelo (010g).
- [x] **T6. Láminas de revisión y ronda 1 de arte.** RF-12, RNF-6
  - Hecho cuando:
    - `ci/player_review.py` deja como artefactos: lámina de las 18 animaciones en `s` y `ne` para cada silueta, lámina comparativa de las dos siluetas, lámina de los 6 tonos de piel sobre cada una (teñido con las rampas del catálogo) y GIF de cada animación en `s` y `ne`;
    - se presentan al usuario en lenguaje llano, con lo que se ve y lo que se pide decidir;
    - el usuario aprueba o pide retoques (ronda 1 de las 3 compartidas con 010f y 010g).
  - Nota (16 dic 2026): hecho. `player_sheets.review` genera ahora, además de lo que había: `animations_<silueta>_sheet.png` (18 animaciones × 6 poses de frente y 6 de lado), `silhouettes_sheet.png` (las dos siluetas lado a lado, a mitad de cada gesto) y los GIF de cada animación en `s` y `ne` para cada silueta (`player_default_…` la silueta por defecto, `player_s2_…` la otra); en `sleep` la ventana se centra en el cuerpo (tumbado era más ancho que la celda; solo en las láminas). Tonos de piel sobre cada silueta ya salían en `skin_tones_sheet.png`. Presentado al usuario el 16 dic 2026 con lo que se ve y las tres opciones; **el usuario aprueba el cuerpo tal cual en la ronda 1 de las 3** (quedan 2 para 010e-g). Cosas que anoté sin tocar: piernas rígidas (en los gestos bajos el jugador se inclina en vez de agacharse), brazo izquierdo separado del cuerpo al dormir y gestos de las manos poco legibles de frente.
- [x] **T7. Retoque de arte según la revisión.** RNF-6
  - Hecho cuando:
    - los retoques pedidos en T6 están hechos y vueltos a exportar solo en las capas afectadas (RF-11), con coherencia, calidad y recuadro en verde;
    - el usuario aprueba el cuerpo, los rasgos y las 18 animaciones de las dos siluetas (si no aprueba, se anota otra ronda: quedan 2 en total para 010f y 010g);
    - se anota en la tarea cuántas rondas se han gastado.
  - Nota (16 dic 2026): hecho sin retoques. El usuario aprobó el cuerpo, los rasgos y las 18 animaciones de las dos siluetas tal cual en la ronda 1 (arte de la ejecución 49587041618, commit 3b79143; no hay nada que volver a exportar). **Rondas gastadas: 1 de 3; quedan 2 para 010f y 010g.**
- [x] **T8. Cierre de la 010e.**
  - Hecho cuando:
    - `pytest` (cobertura 100 % de los módulos nuevos) y `flutter test` en verde y `flutter analyze` limpio;
    - LEEME de `tools/blender` actualizado (silueta 2, gestos, filtro de la 010e);
    - reviewer APROBADO, PR contra develop con el CI en verde, comentario en QUER-45 y MEMORY.md al día; specs/jugador/plan.md y esta lista con la nota de lo medido.
  - Nota (16 dic 2026): hecho. pytest 1902 tests, cobertura 100 % de `player_sheets`, `player_manifest`, `player_plan`, `player_review` salvo una línea previa; `flutter test` 3086 y `flutter analyze` limpio (sin tocar `lib/`, `core/`, dependencias ni GDD). Reviewer: 1.ª pasada CAMBIOS (raíz de `sleep` por el eje equivocado sin comprobación; RNF-4 sin evidencia; sin CI de las láminas) y 2.ª pasada **APROBADO** (16 dic 2026). Cuerpo y rasgos de las 2 siluetas con las 18 animaciones: ejecución 49742384602 en verde; mediciones y riesgos para 010f/010g en `mediciones.md`; LEEME y `specs/jugador/plan.md` al día. RNF-4: datos idénticos y píxeles con ruido del quitaruido entre ejecutores distintos (lo señala el reviewer para el resumen de la PR). Rondas de arte: 1 de 3.
