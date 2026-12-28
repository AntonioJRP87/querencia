# Mediciones de la 010g

## T6 — muestra de 14 capas en el CI (27-28 dic 2026, PR #46, ejecución 52176174797, en verde)

- Muestra: 14 capas (2 cuerpos, 2 rasgos, 3 conjuntos, 5 de pelo, 2 herramientas) × 4 animaciones (`walk`, `sleep`, `dig`, `water`) + 6 referencias.
- Tiempo: ≈ 5,6 h de ejecutor (suma de trabajos); los trabajos más largos son las referencias 1 y 2 (25-29 min) y los cuerpos (19-24 min). El reloj de la ejecución fue de 65 min, con cola.
- Estimación para T7 (sin medir): ≈ 3,9 min de ejecutor por capa y animación → ≈ 810 capas-animación ≈ 50 h de ejecutor. Con los trozos de ≤ 50 min y la concurrencia del CI se espera un reloj de 4-5 h; `merge` (240 min) y `review` (90 min) son el riesgo. El reloj real se mide en T7.
- Escena: todas las comprobaciones OK tras dos arreglos de criterio (ver abajo).
- Referencias (RF-15): `reference-0` 1,974/2; `reference-1` (trenza + festive) 2,461; `reference-2` (pelo largo + rain, s2) 3,674; conjuntos solos 1,2-1,7.
- Ajustes de límites (decididos con el usuario o delegados):
  - Contorno oscuro de capa 0,17 → 0,18 (festive-s1 midió 0,1732).
  - RF-15 con pelo largo o trenza: límites propios 4,5/255 de media y 4 % de píxeles lejos. Causa medida: el pelo se mete en el volumen de la ropa gruesa y su capa solo recorta el cuerpo; en el render completo el cuello de la ropa lo tapa. Cambiar el orden de profundidad empeora (pelo detrás: 12; delante: 4,2).
  - Suelo del pelo al dormir: tolerancia 0,10 tiles (la cabeza descansa sobre su pelo; medido hasta 0,079).
- Anotado para la ronda de arte (T8): desfase de ~0,035 tiles de la herramienta en s2 y el pelo sobre el cuello de la ropa gruesa.
