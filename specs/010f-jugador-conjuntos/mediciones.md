# Mediciones 010f — coste de la ropa

## Muestra T6 (16 dic 2026, PR #45, ejecución 49774666958, commit a1c91db)
Muestra: `winter`, `rain`, `apron` y `festive` en s1 y s2 (8 capas) más cuerpo y rasgos de las dos siluetas, con `idle`, `walk`, `sleep`, `dig` y `celebrate`: 592 renders por capa (74 fotogramas × 8 direcciones), un trabajo por capa.

| Capa | Trabajo | s por render | Atlas (PNG, antes de pasar a WebP) |
|---|---|---|---|
| body-s1 | 22 min | 2,06 | 14,47 MB |
| body-s2 | 25 min | 2,33 | 12,64 MB |
| features-s1 / s2 | 4-5 min | 0,27 | 0,10 MB |
| outfit-rain-s1 / s2 | 28 / 21 min | 2,64 / 1,89 | 13,29 / 11,63 MB |
| outfit-winter-s1 / s2 | 29 / 27 min | 2,70 / 2,43 | 12,57 / 10,94 MB |
| outfit-apron-s1 / s2 | 22 / 11 min | 1,98 / 0,94 | 11,53 / 10,25 MB |
| outfit-festive-s1 / s2 | 23 / 21 min | ≈ 2,1 | 11,01 / 9,82 MB |

- **Segundos por render:** entre 0,94 y 2,70 según el ejecutor (la misma capa tarda el doble en un ejecutor lento); media de la ropa ≈ 2,1 s, algo por debajo de los 3 s del plan (`seconds_per_render`).
- **Coste del catálogo de ropa:** 24 capas × 1840 renders = 44.160 renders × 2,1 s ≈ **26 h de ejecutor** (peor caso con 2,7 s ≈ 33 h). Está por debajo del umbral de 30 h de la tarea; no hace falta reducir nada antes de seguir. Cada capa son 1840 renders (≈ 65 min de media, hasta 83 min en un ejecutor lento): el plan las parte en trozos de ≤ 50 min (2 por capa).
- **Tamaño:** la ropa pesa entre el 70 % y el 90 % del cuerpo. Con el cuerpo completo en ≈ 21-23 MB de WebP por capa (010e), cada capa de ropa saldrá a ≈ 15-20 MB y las 24 a ≈ 0,4-0,5 GB de WebP (estimación; se mide en T8 con las 18 animaciones). Con eso, el arte del jugador (cuerpo, rasgos y ropa) rondará 0,5 GB antes de peinados y herramientas.

## Comprobaciones de calidad (RF-8) de esa muestra
- Píxeles puros, margen con el borde, bucle y pivote: OK en las 12 capas; `apron-s2` 1 píxel puro (límite 5).
- **Bloques lisos: fallan** `winter` (0,39 y 0,37), `festive` (0,32 y 0,43) y `apron-s1` (0,20; límite 0,15). Pasan `rain` (0,05), `apron-s2` (0,09). **Contorno oscuro:** `festive-s1` 0,1587 (límite de capa 0,15).
- Causa: el quitaruido aplana el grano fino y lo que queda son las manchas del segundo tono; en las prendas oscuras la diferencia de luminancia entre los dos tonos era de 12 niveles (en el chubasquero amarillo, que pasa, 22). Arreglo: cada color de ropa lleva ahora su tono oscuro al menos 22 niveles de luminancia por debajo (`cloth.with_gap`, comprobado en pytest) y la chaqueta de `festive` se aclara (azul noche algo más claro) para alejarla del límite del contorno.

## Resultado final de la muestra (23 dic 2026, ejecución 49796553075, commit con `festive` aclarado)
- Las 8 capas de ropa, cuerpo y rasgos pasan RF-8 y RF-9. Tras el 3.er arreglo (grano de 16 px con contraste por color y colores oscuros de `festive` más claros) los bloques lisos quedan: winter 0,14 / 0,13, rain 0,04 / 0, apron 0,08 / 0,03, festive-s2 0,09 (límite 0,15). `festive-s1` pasó con la chaqueta `(0.05, 0.09, 0.27)` y el pantalón `(0.08, 0.08, 0.14)`. No se ha subido ningún límite.

## Exportación completa (T8, 24-25 dic 2026)
- Ejecución 51617285621: 80 de 82 trabajos OK; reloj de la ejecución ≈ 5 h; el `merge` tardó 33 min con 12 capas y 54 min con 6 capas más referencias; localmente, unir las 28 capas llevó ~1,5-2 h de CPU (por eso `merge` 240 min y `review` 90 min, excepción de RNF-3).
- Coste de la ropa ≈ 2,1 s por render, ≈ 26 h de ejecutor en total (24 capas × 1840 renders), como se estimó.
- Tamaño de las 28 capas (cuerpo, rasgos y ropa) en WebP sin pérdida: ≈ 581 MB (4026 ficheros); cada capa de ropa 15-23 MB.
- Único fallo: `festive-s1` `dark_outline` 0,1744 (límite 0,17), corregido aclarando el pantalón (`7e1600c`; simulado ≈ 0,162). No se reejecutó en el CI por decisión del dueño del producto.
- Revisión local con las 28 capas: coherencia entre capas OK (0/0) y sin avisos de fotogramas en el índice (faltan pelo y herramientas, de la 010g).
