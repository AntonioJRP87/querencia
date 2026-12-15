# Tareas 010d — Jugador por capas: la herramienta lista para el catálogo
Estado: aprobado (15 dic 2026)

Hija de specs/jugador/ (spec y plan aprobados el 12 dic 2026). Los RF, RNF y D-n son los de la maestra. Sin arte nuevo: prepara la herramienta para producir el catálogo completo (010e-010g) y el juego (010c, al final).

**Qué cubre:** decisión de la puerta del piloto (14 dic 2026): render por recuadro, WebP sin pérdida, `assets/player` versionado con su comprobación en prod; plan de trozos con los tiempos medidos.

**Rama:** feat/010d-jugador-catalogo (desde develop). **Jira:** QUER-45 sigue En curso (182-184 sin mover).

**Límites:**
- Sin dependencias ni acciones nuevas. Cambios en `lib/` mínimos (solo el lector WebP y el paso de prod); `core/` y `pubspec.yaml` solo si hace falta, preguntando antes.
- El arte del piloto NO se versiona; `assets/player` se crea vacío de arte hasta la 010g.
- Confirmado (15 dic 2026): la revisión del piloto no cuenta como ronda del catálogo (RNF-6).

- [x] **T1. Caja de cada fotograma por proyección.** RF-23, RNF-3
  - Hecho cuando:
    - `sprite_export` calcula, sin renderizar, el recuadro (con margen de 64 px, de `export_config.json`) que contiene la capa en cada fotograma y dirección, a partir de los vértices proyectados por la cámara;
    - la función de proyección es pura y tiene tests de pytest (margen, recorte al lienzo, fotograma vacío);
    - en el CI se compara con la caja de un render completo del piloto: el dibujo no sale de la caja en ningún fotograma.
  - Nota (15 dic 2026): hecho en local (1733 tests pytest). `sprite_export/render_box.py` (RenderBox, box_from_points, spill, border_fractions para T2), `render.box_margin_px` 64 en la config y `ModelScene.render_box()` (esquinas de la caja de cada malla proyectadas; el pelo no cuenta más allá de su malla: lo cubre el margen). `ci/box_checks.py` (paso del job `scene` de sprites-export-player.yml: cuerpo, ropa, pelo y azada, 3 direcciones, 16 muestras sin denoise) se ve en el CI de la PR; si el pelo se sale, subir el margen o medir sus hebras.
- [x] **T2. Render por recuadro en Blender.** RF-23, RNF-3
  - Hecho cuando:
    - `blender_render.py` renderiza solo el recuadro (border render) y coloca el resultado en el lienzo completo antes de recortar;
    - el resultado de las capas del piloto difiere del render completo en media ≤ 0,08/255 y RF-15 sigue pasando;
    - el tiempo por render baja al menos un 80 % en el CI.
  - Nota (15 dic 2026): hecho (1734 tests pytest; CI de la PR verde, ejecución 49500315557). Campo opcional `render_box` del manifiesto (lo pone `ci/player_manifest.py`; sin él, render completo como antes: perro, gallina y jugador de prueba no cambian). `BlenderRenderer._render_body` usa render por borde sin recortar el archivo (`use_border`, `use_crop_to_border` falso) y solo para el cuerpo. Medido en el CI con los ajustes reales: diferencia media 0,0011-0,0069/255 (límite 0,08; peor píxel 36) y tiempo 19 % (cuerpo), 8 % (pelo) y 9 % (azada) del completo, es decir, un ahorro del 81-92 %. Las cajas miden de media el 7,9 % del lienzo (máx. 14,2 %); el margen de 64 px bastó para el pelo (desborde 0 px en 18 fotogramas). Para T3: seconds_per_render con recuadro ≈ 1-2,2 s (cuerpo, ropa), 1 s (pelo, azada).

- [x] **T3. Plan de trozos con recuadro.** RNF-3
  - Hecho cuando:
    - `player_plan` usa los segundos medidos con recuadro (`seconds_per_render`) y recalcula los trozos ≤ 50 min;
    - el resumen del workflow muestra los avisos del plan («se exportan todas las capas»);
    - tests de `ci/player_plan.py` actualizados y matriz ≤ `max_jobs_per_matrix`.
  - Nota (15 dic 2026): hecho (1744 tests pytest). Medido en el CI con recuadro (ejecución 49500816494): trabajos de 2,8 a 9,2 min con ~2-3 min de preparación, es decir 1-2,2 s por render todo incluido; `seconds_per_render` 12 → 3 y `setup_minutes` 10 → 5 (margen para el ejecutor lento). Catálogo completo: 52 capas, 96 trabajos, ≈ 76 h de ejecutor (antes ≈ 267 h). El resumen del trabajo `plan` ya mostraba `plan.log` con los avisos; ahora lo comprueba un test. Cambio de límite aprobado por el usuario (15 dic 2026): las capas del jugador admiten hasta 5 píxeles puros por fotograma (`quality.layer_pure_pixels_max`; el quitaruido del render por recuadro deja 1 en `body-s1 walk e` y falló `export-body 1/3`); perro y gallina siguen en 0 (`quality.pure_pixels_max`).

- [x] **T4. Piloto con recuadro en el CI.** RF-15, RNF-3
  - Hecho cuando:
    - el workflow completo del jugador pasa en el CI con recuadro: `reference[reference-0]` OK, coherencia OK;
    - se anota en `docs/` o `mediciones.md` el tiempo total real frente a los 267 h previstos.
  - Nota (15 dic 2026): hecho. Ejecución 49510067045 en verde (35 min de reloj; cuerpo 22 min, referencia 34 min); `reference[reference-0]` 1,536 (límite 2) y coherencia 0. Detalle y comparación con los 267 h previstos en specs/010d-jugador-catalogo/mediciones.md.

- [x] **T5. WebP sin pérdida en la unión de capas.** RNF-4
  - Hecho cuando:
    - `ci/player_merge.py` escribe los atlas en WebP sin pérdida (Pillow 13.0.0) y el índice lo refleja;
    - un test comprueba que decodificar el WebP da píxeles idénticos al PNG (incluido RGB bajo alfa 0 que la herramienta no usa);
    - RF-15 de la referencia sigue con la misma media.
  - Nota (15 dic 2026): hecho en local (1758 tests pytest; sin subir aún para no cancelar la ejecución de T4 en el CI). `sprite_export/webp_io.py` (encode_lossless con `exact` y método 6, read_webp; Pillow ya estaba aprobado en requirements-ci.txt), `player_merge.merge(..., atlas_format="webp")` y `--format png|webp`; `ExportedModel` lee el archivo que dice el JSON (png o webp), así que la revisión y la referencia no cambian. El test compara cada fotograma de la unión en PNG y en WebP: idénticos. RF-15 confirmado en el CI de la PR (ejecución 49521524978): media 1,529 con WebP frente a 1,536 con PNG; atlas del piloto 27 MB → 18 MB (−33,6 %); ver mediciones.md.

- [x] **T6. Sincronización y lector WebP.** RNF-4
  - Hecho cuando:
    - `tool/sync_player_art.sh` copia `*.webp` y su prueba Dart se actualiza;
    - `PlayerArtSource` y `AtlasLoader` leen WebP (test con un WebP real pequeño);
    - `flutter analyze` sin avisos.
  - Nota (15 dic 2026): hecho en local (3083 tests Dart, `flutter analyze` limpio). `tool/sync_player_art.sh` copia `*.webp` (y `*.png` si el export lo trae) y borra los atlas viejos de los dos tipos; 1 test nuevo. `PlayerArtSource` ya lee el archivo que dice el JSON y `AtlasLoader` decodifica con el códec de Flutter: no hizo falta tocar `lib/`; un test nuevo decodifica un WebP real (`test/fixtures/player/atlas_4x2.webp`, 36 bytes, hecho con Pillow) y comprueba tamaño, píxel opaco y píxel transparente. Falta ver un WebP de verdad en el emulador, pero hoy no hay arte en la app (eso es la 010c).

- [x] **T7. `assets/player` versionado y comprobación de prod.** RF-3
  - Hecho cuando:
    - `assets/player/` existe con su README/PROVENANCE y está declarado en `pubspec.yaml` (preguntar antes: toca pubspec);
    - el paso de prod de `ci.yml` falla si falta `assets/player/player_art_index.json` y sigue prohibiendo `assets/sprites/`;
    - la build de prod local lo verifica. Nota: hasta la 010g la carpeta no contiene arte completo y RF-3 aún no se ejercita en la app (010c).
  - Nota (15 dic 2026): hecho (3086 tests Dart, analyze limpio; pubspec aprobado por el usuario). `assets/player/` tiene un índice **vacío** (`"models": {}`) y un PROVENANCE: así la app de los dos sabores ya lleva la carpeta (entrada `- assets/player/` sin sabores en pubspec) y el paso de prod de `ci.yml` puede exigir `flutter_assets/assets/player/player_art_index.json` sin fallar. El catálogo sigue siendo inválido a propósito (cada capa «is required») hasta que lleguen las 010e-010g; `sync_player_art.sh` sustituirá el índice y la nota. Comprobado con `flutter build apk --flavor prod`: el APK (56,4 MB) trae el índice y la nota y nada de `assets/sprites`. Test nuevo en test/platform/player_art_assets_test.dart.

- [x] **T8. Cierre de la 010d.** 
  - Hecho cuando:
    - suite pytest y `flutter test` en verde, `flutter analyze` limpio, cobertura de la herramienta 100 %;
    - LEEME de `tools/blender` actualizado (recuadro, WebP);
    - comentario en QUER-45 y MEMORY.md al día.
  - Nota (15 dic 2026): pytest y Flutter en verde (1758 + 3086), analyze limpio, cobertura de `sprite_export`/`ci` al 100 % en los módulos nuevos (render_box, webp_io, exported, player_merge); se corrigió el test del paso de prod de ci.yml por su nombre nuevo. LEEME al día (recuadro, WebP, píxeles puros, plan), comentario en QUER-45 y MEMORY.md. Falta el reviewer.
