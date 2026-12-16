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

- Suma de los trabajos de capa: ≈ 2 h 43 min de ejecutor (el plan estimaba 6,8 h: el render real sale a ≈ 1,2 s de media entre las 4 capas con el recuadro; el cuerpo, ≈ 2 s; extrapolar al catálogo con ese dato). Tiempo de reloj de la ejecución: ≈ 55 min (el trozo más largo, 40 min, más el merge). Ningún trabajo roza el límite de 60 min.
- Los ejecutores varían: el mismo trozo de cuerpo tardó 20 min en s2 y 40 min en s1.
- Atlas (WebP sin pérdida): `body-s1` 144 archivos, 24,2 MiB; `body-s2` 144 archivos, 22,4 MiB; `features-s1` y `features-s2` 127 archivos y 0,5 MiB cada una. Total de las 4 capas: ≈ 47,6 MiB. (Los rasgos tienen menos archivos porque los fotogramas vacíos no generan atlas.)
- Comprobaciones: `layer_coherence` OK (0); recuadro sin recorte (`render.box_clipped` no salta); píxeles puros dentro del límite de capa (≤ 5); altura 2 tiles ± 5 % y 7 cabezas en las dos siluetas (job `scene`). RF-15 no se mide: sin ropa ni pelo no hay referencia construible (se mide en la 010g).
- Índice: sin avisos de fotogramas (832 avisos antes del arreglo, ver abajo); el resto de notas son las capas que aún no existen.
- Repetibilidad (RNF-4): ver «Repetibilidad entre dos ejecuciones» más abajo.

### Dos hallazgos de la exportación completa

1. **`celebrate` movía la raíz** (0,14 tiles en el salto) y la herramienta exige que ninguna animación desplace el modelo. Ahora el salto sube el cuerpo y las piernas y la raíz se queda quieta (solo `sleep` la mueve, para tumbarse).
2. **Los gestos de una vez tenían un fotograma de más** (`dig` 13 frente a 12 del catálogo, y lo mismo en los otros 12), lo que habría hecho fallar el índice del juego (RF-3). Ahora el último fotograma de la acción es su última pose y el manifiesto pide `segundos × 24` fotogramas; el exportador los reparte del primero al último y salen `segundos × 12`.

## Riesgos anotados para 010f y 010g (reviewer de la 010e)

- **Brazos en los gestos con la mano alta.** `posing.leg_pose` traslada el hueso del brazo entero para lo que el giro no alcanza: con la mano a 0,5 tiles de altura (`eat`) el brazo sube ≈ 0,47 tiles y se despega del hombro, y con el agarre (`GRIP`, 0,25) ≈ 0,18. Se ve como el brazo separado del cuerpo al dormir y los gestos poco legibles. La ropa (010f) seguirá a los huesos `arm_*` y `body`: si se ve mal, corregirlo con un giro del brazo desde el hombro y no con traslación; gastaría una de las 2 rondas que quedan. El test de alcance (`hypot(dy, dz) ≤ ARM_REACH + 0,05`) no es la condición real (`hypot(dy, L − dz) ≈ L`).
- **Láminas de `sleep`:** la ventana se centra por fotograma, así que el GIF puede vibrar unos píxeles con la respiración (solo revisión).

## Repetibilidad entre dos ejecuciones (RNF-4) y revisión con las láminas nuevas

Ejecución 49742384602 (commit ff4435b, 16 dic 2026), con el arreglo de `sleep`, frente a la 49587041618: las dos exportan las mismas 4 capas y solo cambia la animación `sleep` (la raíz sube por el eje bueno). Se comparan los 542 atlas WebP:

- **Datos:** el JSON es idéntico en las 17 animaciones que no cambian (recuadros, desplazamientos, pivotes, `depth` por fotograma, número de fotogramas). Solo difiere `sleep`, como debe.
- **Píxeles:** 203 atlas son idénticos byte a byte; en los otros 307 sin cambio de contenido la diferencia es ruido del quitaruido: mediana del máximo por atlas 1/255, media 0,02/255, máximo aislado 21/255. Salen de ejecutores distintos (otra CPU); dentro de un mismo ejecutor la herramienta ya demostró píxeles idénticos (`ci/export_checks.py`, spec 006). Así que RNF-4 se cumple en los datos y «los mismos píxeles» solo hasta ese ruido entre ejecutores distintos; la comparación de capas (RF-15, límite 2/255 de media) lo absorbe con margen (0,02).
- **Revisión (`review`):** 1 min 25 s con las láminas nuevas (82 archivos: 4 láminas de capa, `animations_<silueta>`, `silhouettes_sheet`, tonos, 72 GIF, etc.); `merge` 14 min 15 s; `layer_coherence` OK; sin avisos de fotogramas en el índice.
- **`sleep` corregido:** `sleep_above_ground` OK en las dos siluetas (raíz a 0,10 tiles, ningún miembro bajo el suelo).
