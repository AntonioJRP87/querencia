# Mediciones de la 010e

## Cuerpo y rasgos de las dos siluetas con las 18 animaciones (T5)

Ejecución 49587041618 de `sprites-export-player.yml` (commit 3b79143, 15 dic 2026): `body-s1`, `body-s2`, `features-s1` y `features-s2`, 8 direcciones, lienzo 1024, render por recuadro, WebP sin pérdida. El plan dio 8 trabajos (2 por capa) y ≈ 6,8 h de ejecutor con los 3 s por render de la 010d.

| Trabajo | Duración |
|---|---|
| scene | 2 min 33 s |
| export-body s1, trozo 1/2 (idle…) | 39 min 35 s |
| export-body s1, trozo 2/2 (milk…) | 35 min 46 s |
| export-body s2, trozo 1/2 | 19 min 41 s |
| export-body s2, trozo 2/2 | 26 min 58 s |
| export-features s1, trozos 1/2 y 2/2 | 12 min 26 s y 9 min 30 s |
| export-features s2, trozos 1/2 y 2/2 | 9 min 48 s y 9 min 12 s |
| merge | 12 min 17 s |
| review | 40 s |

- Suma de los trabajos de capa: ≈ 2 h 43 min de ejecutor (el plan estimaba 6,8 h: el render real sale a ≈ 1,2 s con el recuadro). Tiempo de reloj de la ejecución: ≈ 55 min (el trozo más largo, 40 min, más el merge). Ningún trabajo roza el límite de 60 min.
- Los ejecutores varían: el mismo trozo de cuerpo tardó 20 min en s2 y 40 min en s1.
- Atlas (WebP sin pérdida): `body-s1` 144 archivos, 24,2 MiB; `body-s2` 144 archivos, 22,4 MiB; `features-s1` y `features-s2` 127 archivos y 0,5 MiB cada una. Total de las 4 capas: ≈ 47,6 MiB. (Los rasgos tienen menos archivos porque los fotogramas vacíos no generan atlas.)
- Comprobaciones: `layer_coherence` OK (0); recuadro sin recorte (`render.box_clipped` no salta); píxeles puros dentro del límite de capa (≤ 5); altura 2 tiles ± 5 % y 7 cabezas en las dos siluetas (job `scene`). RF-15 no se mide: sin ropa ni pelo no hay referencia construible (se mide en la 010g).
- Índice: sin avisos de fotogramas (832 avisos antes del arreglo, ver abajo); el resto de notas son las capas que aún no existen.
- Repetibilidad (RNF-4): la herramienta ya lo comprueba con dos exportaciones iguales en `sprites-export.yml` (`ci/export_checks.py`: JSON y píxeles idénticos); no se ha repetido esta exportación completa.

### Dos hallazgos de la exportación completa

1. **`celebrate` movía la raíz** (0,14 tiles en el salto) y la herramienta exige que ninguna animación desplace el modelo. Ahora el salto sube el cuerpo y las piernas y la raíz se queda quieta (solo `sleep` la mueve, para tumbarse).
2. **Los gestos de una vez tenían un fotograma de más** (`dig` 13 frente a 12 del catálogo, y lo mismo en los otros 12), lo que habría hecho fallar el índice del juego (RF-3). Ahora el último fotograma de la acción es su última pose y el manifiesto pide `segundos × 24` fotogramas; el exportador los reparte del primero al último y salen `segundos × 12`.
