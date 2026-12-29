# Mediciones de la 010g

## T6 — muestra de 14 capas en el CI (27-28 dic 2026, PR #46, ejecución 52176174797, en verde)

- Muestra: 14 capas (2 cuerpos, 2 rasgos, 3 conjuntos, 5 de pelo, 2 herramientas) × 4 animaciones (`walk`, `sleep`, `dig`, `water`) + 6 referencias.
- Tiempo: ≈ 5,6 h de ejecutor (suma de trabajos); los trabajos más largos son las referencias 1 y 2 (25-29 min) y los cuerpos (19-24 min). El reloj de la ejecución fue de 65 min, con cola.
- Estimación para T7 (sin medir): ≈ 3,9 min de ejecutor por capa y animación → ≈ 810 capas-animación ≈ 50 h de ejecutor. Con los trozos de ≤ 50 min y la concurrencia del CI se espera un reloj de 4-5 h; `merge` (240 min) y `review` (90 min) son el riesgo. El reloj real se mide en T7.
- Escena: todas las comprobaciones OK tras dos arreglos de criterio (ver abajo).
- Referencias (RF-15): `reference-0` 1,974/2; `reference-1` (trenza + festive) 2,461; `reference-2` (pelo largo + rain, s2) 3,674; conjuntos solos 1,2-1,7.
- Ajustes de límites (decididos con el usuario o delegados):
  - Contorno oscuro de capa 0,17 → 0,18 (festive-s1 midió 0,1732).
  - RF-15 con pelo largo o trenza: límites propios 4,5/255 de media y 4 % de píxeles lejos (sustituidos en T7 por los de la tabla de más abajo). Causa medida: el pelo se mete en el volumen de la ropa gruesa y su capa solo recorta el cuerpo; en el render completo el cuello de la ropa lo tapa. Cambiar el orden de profundidad empeora (pelo detrás: 12; delante: 4,2).
  - Suelo del pelo al dormir: tolerancia 0,10 tiles (la cabeza descansa sobre su pelo; medido hasta 0,079).
- Anotado para la ronda de arte (T8): desfase de ~0,035 tiles de la herramienta en s2 y el pelo sobre el cuello de la ropa gruesa.

## T7 — exportación completa de las 52 capas (28 dic 2026, PR #46, ejecución 52244686469)

- Plan: 52 capas, 140 trabajos de capa + 27 de referencia (planificados con 4 s por render; antes 3). Ningún trabajo pasó de 39 min.
- Tiempo: 166 trabajos de render en verde = 48,0 h de ejecutor (las referencias, 10,5 h); las capas estuvieron listas a las ≈ 3 h del arranque. El `merge` de las 52 capas tardó 86 min en el CI (2 vCPU, ya con la codificación WebP en paralelo) y 16 min en local (15 núcleos); el `review` completo, 9 min en local.
- Arte: 703 MB de WebP sin pérdida, 6.366 atlas (ropa 518 MB, pelo 99, cuerpos 48, herramientas ≈ 1, rasgos < 1). Índice del arte: 52 capas, sin avisos.
- Calidad: coherencia entre capas OK; 24 conjuntos OK en RF-15 (1,0-1,7 de media).
- Lo que falló y cómo se resolvió:
  - `reference-0` se pasó de 60 min dos veces (16-17 s por render, frente a 4,6 s en `reference-1` con la misma escena; causa no aclarada, solo ese aspecto) y, al faltar su trozo, `merge` descartó lo unido y `review` no corrió. Arreglo: el plan de referencias cuenta 20 s por render (`REFERENCE_SECONDS_PER_RENDER`) y se renderizó solo `reference-0` en 4 trozos con un workflow propio (`sprites-export-player-reference.yml`, 29 min el más largo); `merge` y `review` se ejecutaron en local con los artefactos de las dos ejecuciones.
  - RF-15 con todas las animaciones (18) pedía límites más anchos que los de la muestra de 4: en los píxeles de pelo la diferencia media es 9/255 y en la ropa 0,6. Límites aprobados por el usuario: cualquier peinado ≤ 3,6/255 y ≤ 2,3 %; pelo largo y trenza ≤ 5,5/255 y ≤ 5,3 %; conjuntos sin pelo, 2/255 y 1,25 %. Medidos: reference-0 3,03; reference-1 2,90; reference-2 4,54.
- Valores medidos de RF-15 con las 18 animaciones (peor fotograma de cada aspecto, direcciones s y ne) frente a los límites aprobados:

| Aspecto | Escalón de límites | Peor media | Peor % de píxeles a más de 24/255 |
|---|---|---|---|
| `reference-0` (pelo corto, workwear, s1) | pelo: 3,6 y 2,3 % | 3,03 (`gather/s/2`) | 1,88 % (`sow/ne/3`) |
| `reference-1` (trenza, festive, s1) | pelo largo o trenza: 5,5 y 5,3 % | 2,90 (`gather/s/4`) | 2,34 % (`gather/s/4`) |
| `reference-2` (pelo largo, rain, s2) | pelo largo o trenza: 5,5 y 5,3 % | 4,54 (`gather/s/7`) | 4,41 % (`gather/s/0`) |

  Los límites son el peor valor medido + ~20 %: 3,03 → 3,6; 1,88 % → 2,3 %; 4,54 → 5,5; 4,41 % → 5,3 %. La trenza se queda en el escalón ancho porque su 2,34 % ya supera el 2,3 % del escalón intermedio. Los 24 conjuntos sin pelo midieron entre 1,0 y 1,7 de media. Solo se midió una muestra por escalón (3 aspectos): los demás peinados (`bob`, `bun`, `buzz`, `curly`, `ponytail`) heredan el escalón intermedio sin haberse medido en una referencia; si uno lo supera al añadirse una referencia nueva, se mide y se decide con el dueño del producto.
- Ejecución completa en GitHub (29 dic 2026, run 52468589447, commit vacío sobre `d4d4c35`): verde de principio a fin, unos 5 h de reloj. `scene` 20 min, `merge` 1 h 36 min (límite 360), `review` 15 min (límite 150); 160 trabajos en verde en la API. Confirma que `merge` y `review` completos pasan juntos en el CI de GitHub.
