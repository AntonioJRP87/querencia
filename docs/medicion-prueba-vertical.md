# Medición de la prueba vertical (spec 008)

Informe de la integración del perro, la gallina y el jugador de prueba en el mapa grande (sabor dev), medido el 10 dic 2026 con el commit `5c348d5` de la rama (las mediciones de coste del jugador y del contador de la sección 3, con el mismo código y parches temporales no versionados) `feat/008b-integracion-juego-medicion`. Cubre RF-23 y RF-25 a RF-29.

**Cómo leerlo.** Todo lo medido sale del emulador Android «sdk_gphone16k_arm64» (Pixel, Android 17, pantalla 1080 × 2424) en modo `profile`. El emulador pinta con una GPU emulada: sirve para comparar escenas entre sí y para ver la lógica del juego, **no** como referencia de fps de un móvil. El móvil físico del dueño del producto es muy antiguo y no vale de referencia (decisión del 9 dic); **los fps de un móvil físico de gama media siguen sin medirse** (RF-26) y quedan como pendiente.

## 1. Escenas de medición (RF-25)

Mapa grande, jugador quieto, cámara fija, todos los animales a la vista (el perro más 29 gallinas como máximo). Cada pasada: 5 s de calentamiento y 20 s de captura, 3 repeticiones; las cifras son la media de las 3 (milisegundos). «Lógica» es el tiempo de `update` del juego y «dibujo» el de `render` en el hilo de Dart; «fotograma» es el tiempo total de un fotograma que da el motor.

| Escena | Pasada | Lógica (media) | Dibujo (media) | Raster (media / p95) | Fotograma (media / p95) |
|---|---|---|---|---|---|
| 1 animal | A | 0,05 | 0,27 | 2,45 / 3,27 | 4,83 / 6,47 |
| 10 animales | A | 0,11 | 0,28 | 2,48 / 3,26 | 4,88 / 6,61 |
| 20 animales | A | 0,12 | 0,28 | 16,54 / 18,33 | 19,09 / 20,69 |
| 20 animales | B | 0,11 | 0,28 | 3,14 / 4,17 | 5,49 / 7,67 |
| 30 animales | A | 0,12 | 0,27 | 16,55 / 18,84 | 19,00 / 20,78 |
| 30 animales | B | 0,14 | 0,31 | 2,65 / 3,44 | 4,94 / 6,56 |
| 30 animales | C | 0,13 | 0,30 | 2,60 / 3,31 | 4,82 / 6,26 |
| 30 animales | D | 0,12 | 0,27 | 3,19 / 4,22 | 5,53 / 7,74 |

Las pasadas son ejecuciones distintas de la app (se cierra y se vuelve a abrir cada vez). Lo que se ve:

- **La lógica y el dibujo en Dart son casi nulos** (≤ 0,31 ms de media, p95 ≤ 0,46 ms) y apenas suben con el número de animales: de 1 a 30 animales la lógica pasa de 0,05 a 0,12–0,14 ms. El `HenBrain` de 29 gallinas por fotograma no es un problema.
- **El tiempo de fotograma del motor tiene dos modos en el emulador**: unos 5–8 ms (6 de las 8 pasadas) y unos 19–21 ms (2 pasadas, una de 20 y otra de 30 animales), en las que el raster espera al refresco de pantalla del emulador. No depende del número de animales (la escena de 30 sale de las dos formas, la de 1 solo de la rápida). Por eso **el p95 ≤ 16,6 ms de RF-26 no se puede dar por cumplido ni por incumplido con este emulador**: en 6 de 8 pasadas pasa con holgura (p95 entre 6,3 y 7,7 ms), pero es una GPU emulada.
- Con 30 animales a la vista todos se dibujan (`visible = 30` en las tres repeticiones).

## 2. Memoria (RF-23, RF-27)

**Memoria de texturas** (estimación de las definiciones, Σ ancho × alto × 4 de cada atlas cargado; es lo que muestra el contador del juego):

| Modelo | Fotogramas | Atlas | Texturas |
|---|---|---|---|
| border-collie (perro) | 336 | 3 | 32,6 MiB |
| hen (gallina) | 368 | 1 | 12,5 MiB |
| test-player (jugador, lienzo 1024) | 256 | 3 | 40,3 MiB |
| **Total cargado en el mapa grande** | | 7 | **85,4 MiB** |

Es el 33 % de los 256 MB por zona del GDD. No depende de la escena: se cargan los tres modelos aunque haya un solo animal. Antes de poner el jugador real eran 45,1 MiB: el jugador, con su lienzo de 1024 px, pesa más que el perro y la gallina juntos.

**Memoria del proceso** (informativo, `dumpsys meminfo`, TOTAL PSS): 145–155 MB con cualquier escena (1 animal 151,6; 10 animales 146,1; 20 animales 146,7; 30 animales 145,2–155,0). El «Graphics» del emulador sale 0 y no sirve.

**Ciclos de abrir y cerrar el mapa ×3 (RF-23).** El arte se libera al salir (el `ArtBundle` se destruye y hay un test de ello); al volver a entrar el contador vuelve a 85,4 MiB. Memoria del proceso en el menú de dev y en cada ciclo:

| Momento | PSS |
|---|---|
| Menú, antes del primer ciclo | 121,0 MB |
| Ciclo 1: mapa abierto / cerrado | 147,3 / 153,0 MB |
| Ciclo 2: mapa abierto / cerrado | 156,0 / 148,5 MB |
| Ciclo 3: mapa abierto / cerrado | 149,4 / 154,9 MB |

**Resultado: cumple RF-23**, que se mide con la memoria de texturas (decisión del 10 dic 2026): tras cada ciclo vuelve a los mismos 85,4 MiB de partida. La memoria del proceso solo se informa: tras 3 ciclos queda un 28 % por encima del menú inicial, sin crecer ciclo a ciclo (oscila entre 148 y 156 MB después del primero), lo que no apunta a una fuga; lo más probable es que el motor y el recolector de Dart conserven memoria que el proceso no devuelve al sistema.

## 3. Carga, peso del arte y del paquete (RF-27)

- **Tiempo de carga**: de tocar «Big map» a tener el mapa y el jugador dibujados pasan entre 0,34 y 0,53 s (se ha mirado la pantalla cada 0,2 s; en seis ejecuciones salió ≤ 0,61 s como cota). El GDD pide menos de 2 s. **Cumple** con mucho margen, en el emulador y con el arte en disco local.
- **Arte en disco**: 17,5 MB de PNG y JSON (`assets/sprites`): perro 7,2 MB, gallina 3,1 MB y jugador 7,2 MB.
- **Paquete de instalación** (APK `release`): prod 55,1 MB (sin arte de prueba) y dev 77,1 MB (ambos APK `release` universales, sin dividir por arquitectura). De la diferencia de 22 MB, 17,8 MB son el arte de prueba (comprimido en el APK, medido con `unzip -lv`); los ~4 MB restantes no se han desglosado y se atribuyen al código y los mapas solo-dev (herramientas de dev, mapa grande). El objetivo del GDD es ≤ 500 MB.

**Coste del jugador de 1024 px (RF-31), medido el 10 dic 2026 en el emulador Pixel, escena de 30 animales.** Se compara el jugador real (atlas de 1024 px) con el jugador provisional (cápsula), con el mismo código y 6 repeticiones de cada uno (2 sesiones × 3):

| Jugador | Lógica (media) | Dibujo (media) | Memoria de texturas |
|---|---|---|---|
| Real (1024 px) | 0,12 ms | 0,29 ms | 85,4 MiB |
| Provisional (cápsula) | 0,13 ms | 0,31 ms | 45,1 MiB |

La diferencia en CPU (lógica y dibujo) no se distingue del ruido: el jugador real no añade tiempo medible en Dart. **Su coste real es de memoria: +40,3 MiB (el 47 % del total).** El tiempo de raster y de fotograma de estas sesiones salió en el modo de espera al refresco del emulador (raster ≈ 16,5 ms en todas las pasadas), así que el coste de GPU del lienzo de 1024 px no se puede aislar aquí: queda para un móvil de gama media.

**Coste del contador de medición (RNF-6), medido en las mismas condiciones.** Se compara la app con el contador en pantalla (con su renovación cada 0,5 s) y sin él:

| Contador | Lógica (media) | Dibujo (media) |
|---|---|---|
| Con contador | 0,12 ms | 0,29 ms |
| Sin contador | 0,13 ms | 0,30 ms |

Diferencia dentro del ruido (≤ 0,01 ms). La sonda de medición en sí cuesta unos 0,16 µs por fotograma (microbenchmark de sus llamadas por fotograma en un test, 200 000 fotogramas), unas 100 000 veces menos que el presupuesto de 16,6 ms. Dato aparte: el juego recalcula el orden de profundidad de los animales en cada fotograma (una lista y un mapa nuevos), y ya está dentro de los 0,12–0,14 ms de lógica medidos.

## 4. Peor caso del GDD, solo como estimación (RF-29)

El GDD pide 60 fps con 30 animales, 8 vecinos y fauna en escena. Con los tamaños medidos, y **extrapolando de forma lineal** (cada animación cuesta lo que costó la media de las tres de prueba; los fotogramas, a 12 por segundo y 8 direcciones), el orden de magnitud de las texturas es este:

| Pieza | Base medida | Estimación con las animaciones del GDD |
|---|---|---|
| Jugador (19 animaciones, 8 direcciones) | 40,3 MiB con 3 animaciones (13,4 MiB cada una) | ≈ 255 MiB |
| Perro (24 animaciones, una raza) | 32,6 MiB con 3 (10,9 MiB cada una) | ≈ 260 MiB |
| Gallina (10 animaciones; las otras 4 especies son más grandes) | 12,5 MiB con 3 (4,2 MiB cada una) | ≈ 42 MiB por especie, etapa y color |
| 8 vecinos (como el jugador, sin contar las 19 animaciones) | 13,4 MiB por animación | ≈ 100 MiB cada uno con 8 animaciones, ≈ 800 MiB en total |

Solo el jugador o solo el perro ya llegan al presupuesto de 256 MB de la zona, y todo junto supera con mucho el GB. En disco (PNG), la relación es de 1 a 4–5 sobre la memoria, y las 54 variantes de perro del GDD (6 razas × 3 pelajes × 3 edades) ocuparían más de 1 GB si cada una fuera su propio atlas. **Con el formato actual (todos los fotogramas de todas las animaciones en RGBA en memoria) el objetivo de 256 MB por zona no se cumple en el peor caso.** Es una estimación con la forma de los modelos de prueba, no una medición.

## 5. Opciones para cumplir los objetivos (RF-28, ninguna aplicada)

Efecto estimado sobre la memoria de texturas; hace falta la aprobación del dueño del producto antes de aplicar ninguna.

| Opción | Efecto estimado | Coste / riesgo |
|---|---|---|
| Cargar por demanda: solo las animaciones en uso (reposo, caminar y correr siempre; el resto al empezar la acción) y liberar con una caché LRU | Jugador: de ≈ 255 a ≈ 40–70 MiB; perro y vecinos igual | Hay que prever la carga antes de cada acción para que no haya tirones |
| Guardar 5 direcciones y reflejar las otras 3 (SO, O, NO ↔ SE, E, NE) | −37,5 % | Los modelos deben ser simétricos (el perro con mancha en un lado no lo es) |
| 8 fotogramas por segundo en las animaciones que no son de marcha (en vez de 12) | −33 % en ellas | Movimiento menos fluido |
| Vecinos con menos animaciones y un solo atlas compartido por varios | Reduce la parte de los 8 vecinos, la mayor | Menos variedad |
| Variantes de color, raza y edad por teñido en el juego en vez de atlas propios | Evita los > 1 GB de disco de las variantes | Hay que ver si el teñido mantiene la calidad del arte |
| Reducir el tamaño de pintado del jugador (por ejemplo, 0,75 de escala) | −44 % de memoria en el jugador (el lienzo de 1024 px es su mayor coste: 4 veces el de 512) | Menos nitidez en pantallas grandes |
| Textura comprimida (ASTC) | ≈ −75 % en memoria | Flutter no la ofrece hoy en `dart:ui`: exigiría trabajo nativo; sin aprobar |

Para los fps: con lo medido no hay nada que optimizar en el código del juego (lógica y dibujo < 0,5 ms). Lo que falta es medirlo en un móvil de gama media real.

## 6. Decisiones pendientes del dueño del producto

1. **RF-26**: medir los fps con un móvil físico de gama media (el actual no sirve de referencia).
2. ~~RF-23~~: decidido el 10 dic 2026: se mide con las texturas (cumple).
3. **Presupuesto de memoria y peso** (apartados 4 y 5): elegir qué opciones se estudian en una spec propia antes del hito 2; con el formato actual el peor caso del GDD no cabe en 256 MB.
4. **QUER-383** (sombra renderizada): sigue abierta; el juego usa una sombra elíptica provisional bajo cada actor (35 % de opacidad).
