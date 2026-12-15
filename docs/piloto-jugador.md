# Piloto del jugador por capas (spec 010, 010b2)

Informe para decidir antes de producir el catálogo (puerta del plan, apartado 9). Estado: **decidido el 14 dic 2026** (sección 5). Cifras completas y método: `specs/010b2-jugador-piloto/mediciones.md`. Medido el 14 dic 2026.

## 1. Qué es el piloto

Una sola silueta (s1) con cuerpo, rasgos, el conjunto `workwear`, el peinado `short` y la azada, en 5 animaciones (reposo, caminar, correr, caminar sin energía y cavar), 8 direcciones, lienzo de 1024. El arte es provisional (piezas simples con color y manchas); sirve para medir coste, no para juzgar el estilo final. Las 12 ropas y los 8 peinados del catálogo no existen todavía: en las láminas aparecen como cuerpo desnudo.

## 2. Lo que sale bien

- **Las capas encajan:** la coherencia entre capas pasa (0 fallos) y la composición por profundidad frente al render de referencia de una pieza da una media de **1,42/255** (límite 2). Solo se pudo probar el aspecto por defecto, no los 3 de la spec: los otros dos necesitan capas que el piloto no tiene.
- **Memoria:** unos **50 MiB de pico** (37,5 MiB de residentes; 42,1 con «caminar sin energía») frente a 64 MB. No hace falta tocar la escala del GDD. El tiempo de hornear los clips (RF-25) se mide en la spec del juego (010c).
- **Velocidades:** 1,6 / 0,96 / 3,43 tiles/s, dentro de lo previsto.

## 3. Lo que preocupa

| Tema | Dato | Consecuencia |
|---|---|---|
| Peso del arte | ≈ 1,03 GiB en PNG para el catálogo | Google Play admite 200 MB de descarga base |
| Formato con pérdida | WebP con pérdida (−69 a −79 %) **no pasa RF-15**, ni a q98 (2,32 frente a 2) | Solo vale si se relaja la comprobación o se juzga a ojo |
| Tiempo de CI | ≈ 267 h de ejecutor, ≈ 13 h de reloj con 20 trabajos | No cabe en una tarde; cada ronda de arte costaría medio día |

## 4. Opciones

**Formato del arte (D-2)**

| Opción | Tamaño del catálogo | RF-15 | Nota |
|---|---|---|---|
| PNG | ≈ 1,03 GiB | OK | Lo más simple; no cabe en 200 MB |
| WebP sin pérdida | ≈ 0,73 GiB | OK (mismos píxeles) | −31 % sin tocar la calidad; sigue sin caber |
| WebP con pérdida (q90) | ≈ 0,21 GiB | FALLA (2,94) | Tampoco cabe (≈ 226 MB y el resto de la app); exige además relajar RF-15 o juzgar a ojo |
| Reparto en paquetes de activos | — | — | Otra spec, con trabajo nativo en Android e iOS |

**Coste de render (RNF-3)**

| Opción | Horas de ejecutor | Horas de reloj (20 trabajos) |
|---|---|---|
| Como está (48 muestras, lienzo entero) | 267 | ≈ 13 |
| 24 muestras | 231 | ≈ 12 |
| **Renderizar solo el recuadro del dibujo** (+64 px) | **34** | **≈ 2** |

Renderizar el recuadro ahorra el 83-97 % por capa y da la misma imagen (diferencia media ≤ 0,08/255 sobre 255). No está implementado en la herramienta: es trabajo nuevo (calcular el recuadro por proyección antes de renderizar) y habría que rehacer el tamaño de los trozos del plan. Bajar a 24 muestras apenas ayuda (−14 %), porque casi todo el tiempo es fijo.

## 5. Decisiones que pide el piloto al dueño del producto

1. **Revisión del arte del piloto** (láminas y GIF, ver abajo): ¿el nivel de calidad y la composición de capas valen como base? La revisión del piloto no cuenta como ronda de revisión del catálogo (pendiente de confirmar).
2. **Formato** de entrega del arte: PNG, WebP sin pérdida o WebP con pérdida (y, en ese caso, qué hacer con RF-15).
3. **CI por catálogo:** aceptar ≈ 13 h de reloj por exportación completa, o pedir antes el render por recuadro (≈ 2 h).

La escala (sprites a 1,5× en lugar de 2×) no hace falta: la memoria cabe.

**Decisión (14 dic 2026):** (1) el arte del piloto vale como base; (2) formato WebP sin pérdida ahora y reparto en paquetes de activos más adelante, como otra spec; (3) se implementa el render por recuadro antes de producir el catálogo. Pendiente de confirmar: que esta revisión no cuenta como ronda del catálogo.

## 6. Qué mirar en el arte

Artefacto `player-review` de la ejecución del piloto (o la carpeta local de la revisión): `outfits_sheet.png`, `hairstyles_sheet.png`, `skin_tones_sheet.png`, una lámina por capa (`player-<capa>_sheet.png`: filas = animaciones, columnas = 8 direcciones) y GIF del aspecto por defecto de cara (`s`) y de tres cuartos (`ne`) en las 5 animaciones (`player_default_<animación>_<dirección>.gif`). Conviene fijarse en:

- que ropa, pelo y rasgos queden en su sitio en todas las direcciones y no se coman unas a otras;
- que la azada solo aparezca al cavar y siga la mano;
- el contorno oscuro de las capas (límite propio del 15 %, pendiente de revisar con las láminas).

## 7. Pendiente de otras specs

- Horneado de capas y tiempo de cambiar de aspecto (RF-25): 010c.
- Producción del catálogo: 010d, con las decisiones de la sección 5.
