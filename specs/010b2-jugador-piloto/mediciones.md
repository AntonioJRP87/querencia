# Mediciones del piloto del jugador (010b2, T8)

Estado: medidas hechas el 14 dic 2026; base del informe de T9 (`docs/piloto-jugador.md`).

Piloto: silueta 1, capas `body-s1`, `features-s1`, `outfit-workwear-s1`, `hair-short-s1` y `tool-hoe`; animaciones reposo, caminar, correr, caminar sin energía y cavar; lienzo de 1024, 8 direcciones. Ejecución de las capas: 49306898011 (commit 90adea3). Ejecución de los tiempos: 49321790869 (commit 65a8925). Las mediciones de arte se hicieron sobre los artefactos de la primera (`tool/sync_player_art.sh`, carpeta temporal; nada versionado, D-2). Las cifras salen de scripts de medida no versionados salvo `ci/timing_player.py`.

## 1. Área por fotograma (RNF-1)

Caja recortada de cada fotograma con dibujo:

| Capa | Fotogramas | Media (px) | Media (KiB a 4 B/px) | Máx. (px) |
|---|---|---|---|---|
| Cuerpo | 488 | 35 495 | 139 | 63 140 |
| Rasgos | 427 (61 vacíos, de espaldas) | 191 | 1 | 400 |
| Pelo `short` | 488 | 3 422 | 13 | 3 600 |
| Ropa `workwear` | 488 | 30 522 | 119 | 53 460 |
| Azada | 102 (2 vacíos) | 2 298 | 9 | 4 410 |

## 2. Memoria estimada (RNF-1: 64 MB)

Horneado = unión de las cajas de las capas visibles de cada fotograma × 4 B/px (lo que ocuparía el atlas horneado por clip, sin el margen del empaquetado). La azada solo cuenta en cavar.

| Clip (8 direcciones) | Fotogramas | Media (px) | MiB |
|---|---|---|---|
| Reposo | 96 | 30 000 | 11,0 |
| Caminar | 96 | 43 359 | 15,9 |
| Correr | 64 | 43 637 | 10,7 |
| Caminar sin energía | 128 | 41 978 | 20,5 |
| Cavar | 104 | 34 554 | 13,7 (1,7 por dirección) |

- Residentes reposo + caminar + correr: **37,5 MiB**; con caminar sin energía en lugar de caminar: **42,1 MiB**; los cuatro a la vez: 58,0 MiB.
- Pico estimado = residentes (el peor, 42,1) + cavar en una dirección (1,7) + el transitorio de hornear un clip (≈ 6, estimado del plan, **no medido**) ≈ **50 MiB**: cabe en 64 MB con un 22 % de margen. El plan estimaba 44 en régimen y 56 de pico.
- Lo medido es la superficie de dibujo del piloto; la ropa y el pelo finales pueden ser mayores (el margen es del 22 %). El tiempo de hornear (RF-25) y la memoria real en el emulador quedan para la 010c.

## 3. Peso del arte (D-2)

KB por fotograma (todos los fotogramas del JSON, también los vacíos):

| Capa | PNG | WebP sin pérdida | WebP q90 |
|---|---|---|---|
| Cuerpo | 27,5 | 17,8 (−35 %) | 5,3 (−81 %) |
| Rasgos | 0,1 | 0,1 | 0,1 |
| Pelo | 3,8 | 2,6 (−30 %) | 1,3 (−66 %) |
| Ropa | 19,7 | 14,0 (−29 %) | 3,6 (−82 %) |
| Azada | 1,8 | 1,3 (−29 %) | 0,6 (−67 %) |
| **Piloto entero** | 24,6 MiB | 16,6 MiB | 4,9 MiB |

**RF-15 sobre los atlas recodificados** (composición neutra frente a la referencia, que no se recodifica; límite: media ≤ 2/255):

| Formato | Media | Resultado |
|---|---|---|
| PNG | 1,424 | OK |
| WebP sin pérdida | 1,424 | OK (mismos píxeles) |
| WebP q98 (−69 % de peso) | 2,319 | FALLA |
| WebP q95 (−74 %) | 2,495 | FALLA |
| WebP q90 (−79 %) | 2,944 | FALLA |

Hallazgo: **ningún WebP con pérdida pasa RF-15 con el umbral actual**, ni siquiera q98 (la pérdida de color del WebP, que submuestrea el croma, mueve la media por encima de 2/255). La comprobación solo mide la media; con otro umbral o juez humano la decisión sería de arte.

## 4. Coste de render (RNF-3)

Medido en un solo ejecutor (`ci/timing_player.py`, 4 fotogramas por capa: 2 direcciones × 2 fotogramas, cada uno renderizado 4 veces en el mismo proceso). «Recuadro» = caja del dibujo del fotograma + 64 px de margen (en la prueba, la caja sale de un primer render completo; en producción habría que calcularla antes, por proyección: **no está implementado**).

| Capa | 48 muestras, lienzo entero | 24 muestras, lienzo entero | 48, recuadro | 24, recuadro | Diferencia media en el recuadro (0-255) / máx. |
|---|---|---|---|---|---|
| Cuerpo | 14,65 s | 12,65 s | 2,50 s | 1,91 s | 0,047 / 37 |
| Rasgos | 14,31 s | 12,52 s | 0,49 s | 0,41 s | 0,003 / 8 |
| Ropa | 14,69 s | 12,71 s | 2,40 s | 1,80 s | 0,041 / 26 |
| Pelo | 15,50 s | 13,27 s | 1,09 s | 0,83 s | 0,082 / 40 |
| Azada | 14,33 s | 12,48 s | 0,83 s | 0,64 s | 0,021 / 23 |

- Bajar de 48 a 24 muestras solo ahorra ≈ 14 %: la mayor parte del tiempo es fijo (eliminación de ruido y composición del lienzo de 1024²), no depende de las muestras.
- El recuadro ahorra el **83 % en cuerpo y ropa, el 93-97 % en pelo, rasgos y herramienta**, con una diferencia media de ≤ 0,08/255 respecto a renderizar todo el lienzo (los máximos de 20-40/255 son píxeles sueltos de ruido de borde).
- Los segundos del export real varían mucho entre ejecutores (3-15 s por render para la misma capa), así que las horas de abajo parten de las medias de la ejecución 49306898011 (cuerpo 8,45 s, rasgos 8,6, ropa 12,4, pelo 11,4, azada 6,2, referencia 4,5) escaladas con las proporciones de esta tabla. Lo medido en el ejecutor de este experimento (más lento) sube las horas un 30 %.

## 5. Extrapolación al catálogo completo

Catálogo: 2 siluetas × (cuerpo + rasgos) + 24 ropas + 16 peinados = 44 capas de 1840 fotogramas, 8 herramientas de 96 fotogramas y 3 referencias de 230 × 2 direcciones (≈ 83 000 renders).

| Escenario | Horas de ejecutor | Horas de reloj con 20 trabajos |
|---|---|---|
| Hoy: 48 muestras, lienzo entero | 267 | ≈ 13,4 |
| 24 muestras | 231 | ≈ 11,6 |
| Recuadro, 48 muestras | 34 | ≈ 1,7 |
| Recuadro, 24 muestras | 25 | ≈ 1,3 |

(Sin contar la preparación de cada trabajo, ≈ 5 min × el número de trabajos, ni el recorte y empaquetado, que no se midieron aparte. Con el recuadro habría que revisar el tamaño de los trozos del plan: hoy son de ≤ 50 min de render y saldrían ≈ 5 veces más largos.)

Tamaño de la app (ropa `workwear` como patrón de todas las ropas, pelo `short` de todos los peinados):

| Formato | Tamaño del arte del catálogo |
|---|---|
| PNG | ≈ 1,03 GiB |
| WebP sin pérdida | ≈ 0,73 GiB |
| WebP q90 | ≈ 0,21 GiB (no pasa RF-15) |

Google Play admite 200 MB de descarga base: ningún formato cabe (q90 son ≈ 226 MB, más el resto de la app); todos exigen reparto por paquetes de activos (otra spec) o menos arte en prod.

## 6. Qué decide el dueño del producto (T9)

1. Formato: PNG, WebP sin pérdida o WebP con pérdida (esto último pide relajar RF-15 o juzgar a ojo).
2. Escala si no cabe en 64 MB: con ≈ 50 MiB de pico no hace falta tocar la escala del GDD.
3. Cuánto CI acepta: 267 h de ejecutor (≈ 13 h de reloj) tal como está, o ≈ 34 h (≈ 2 h) si se implementa el render por recuadro (trabajo nuevo en la herramienta; lo medido sugiere calidad equivalente).
