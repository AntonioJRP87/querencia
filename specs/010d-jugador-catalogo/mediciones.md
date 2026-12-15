# Mediciones de la 010d

## Piloto completo con render por recuadro (T4)

Ejecución 49510067045 de `sprites-export-player.yml` (commit 65b6397, 15 dic 2026), piloto de la 010b2: 5 capas (cuerpo, rasgos, `workwear`, `short`, `hoe`), animaciones idle, walk, run, walk-tired y dig, 8 direcciones, lienzo 1024. Todo en verde, 35 min de reloj de principio a fin.

| Trabajo | Duración |
|---|---|
| scene | 1 min 20 s |
| export-tool (hoe) | 1 min 54 s |
| export-features | 3 min 15 s |
| export-hair (short) | 6 min 05 s |
| export-outfit (workwear) | 9 min 17 s |
| export-body | 22 min 09 s |
| export-reference (reference-0) | 33 min 39 s (sin recuadro: render completo del jugador) |
| merge | 24 s |
| review | 1 min 36 s |

- Suma de los trabajos de capa: ≈ 43 min de ejecutor (la 010b2 estimaba ≈ 8,5 h para el mismo piloto con 12 s por render; el cálculo de entonces daba 267 h para el catálogo y hoy da ≈ 76 h con 3 s por render y 5 min de preparación).
- Con 3 s por render el plan junta las 5 animaciones del cuerpo en un solo trabajo (22 min de los 60 permitidos); el pelo y la ropa quedan por debajo de 10 min.
- RF-15: `reference[reference-0]` OK con media 1,536/255 (límite 2); con el render completo de las capas daba 1,424. La subida (0,11) es el ruido del quitaruido en el recuadro: sigue dentro del límite, pero deja menos margen; vigilarlo cuando haya más capas.
- `layer_coherence` OK (0). Las notas del informe son las del piloto (faltan las capas que aún no existen) y no bloquean.
- Cuello de botella ahora: la referencia (34 min, un trabajo por aspecto). No usa recuadro; si el catálogo la hace más larga, se puede renderizar por recuadro también o repartir por animación.

## WebP sin pérdida (T5)

Ejecución 49521524978 (commit 17517ba), el mismo piloto:

| | PNG (49510067045) | WebP sin pérdida |
|---|---|---|
| Atlas (163 archivos) | 27 MB (27 432 KB) | 18 MB (18 208 KB) |
| Diferencia | | −33,6 % |
| `reference[reference-0]` | 1,536 | 1,529 (límite 2) |

El job `review` lee los `.webp` unidos y `layer_coherence` sigue en 0. El tamaño estimado del catálogo en PNG (≈ 1,03 GiB) pasa a ≈ 0,68 GiB con este ahorro.

## Riesgos anotados por el reviewer

- Si el dibujo toca el borde del recuadro, el render sale cortado en recto: ahora `BlenderRenderer` lo detecta (`render.box_clipped`, alfa ≥ 0,05 en el perímetro del recuadro que no es el borde del lienzo) y falla en vez de exportar. Antes de producir la 010f/010g hay que pasar `ci/box_checks.py` con peinados largos y ropa suelta (hoy solo prueba cuerpo, ropa de trabajo, pelo corto y azada); si se corta, subir `render.box_margin_px`.
- `box_checks.py` falla si el recuadro tarda más del 50 % del completo (hoy 8-19 %): es un criterio de tiempo en un ejecutor compartido; si parpadea, subir el límite, no quitarlo.
