# Spec 007 — Modelos de la prueba vertical: perro border collie y gallina
Estado: aprobada (5 dic 2026; cambios del usuario del mismo día incorporados: duraciones, proporciones, cabeza 0,35 ± 0,05, respuestas a la clarificación)
Jira: QUER-33 (historia; subtareas QUER-150 perro y QUER-151 gallina; QUER-152 queda para la spec de integración) · Épica QUER-2 · Carpeta fijada por el usuario: specs/007-modelos-prueba-vertical.

## Contexto y objetivo
La prueba vertical (QUER-33) es la puerta de calidad del arte: antes de producir los cientos de renders del juego hay que comprobar que el estilo semirrealista pintado de la guía (docs/guia-estilo.pdf) se consigue con los modelos y el pipeline de exportación de la spec 006. Esta spec cubre solo la parte de arte: dos modelos 3D, un **perro adulto border collie** y una **gallina adulta**, creados por script en Blender (nadie del equipo tiene Blender en local; el arte lo genera Claude y se exporta en el CI), con las animaciones mínimas para probarlos y exportados en 8 direcciones como atlas PNG y JSON. No toca la app.

Por qué estos dos: el perro es el personaje más importante después del jugador y el que más animaciones tiene (GDD §8, §13); la gallina es la primera especie de granja (GDD §7). Si el pelo del perro y las plumas de la gallina se ven bien, el resto de pelajes y especies es repetición con otro color o proporción.

**QUER-33 solo se cierra con la spec de integración en el motor (la siguiente): esta spec entrega los modelos exportados y aprobados, pero no «animados en el motor», ni la validación de memoria y fps (QUER-152).**

## Usuarios
- Dueño del producto (dirección de arte): aprueba la calidad de las imágenes exportadas contra la guía de estilo.
- Equipo de desarrollo: recibirá los atlas y el JSON para integrarlos en el juego (spec posterior).
- Claude (generador del arte): crea y retoca los modelos con scripts.

## Historias de usuario
- HU-1. Como dueño del producto, quiero ver el perro border collie animado en las 8 direcciones para comprobar que el pelo, el volumen y las proporciones cumplen la guía antes de producir las demás razas.
- HU-2. Como dueño del producto, quiero ver la gallina animada en las 8 direcciones para comprobar que las plumas y el tamaño relativo al perro y al jugador son creíbles.
- HU-3. Como desarrollador, quiero que ambos modelos se exporten solos en el CI con la herramienta de la spec 006 para poder descargar los atlas y el JSON sin tener Blender.
- HU-4. Como dueño del producto, quiero que lo medible se compruebe con cifras en el CI, y poder juzgar a ojo lo que no se puede medir, en láminas hechas para eso.

## Definiciones
- **Modelo de la prueba vertical:** el perro border collie adulto o la gallina adulta descritos aquí, con una sola variante de pelaje o plumaje cada uno.
- **Animaciones mínimas:** perro: reposo, caminar y correr; gallina: reposo, caminar y comer. El resto de las 24 del perro y las 10 de la granja (GDD §13) queda para producción.
- **Exportación:** la de la herramienta de la spec 006 (atlas PNG y JSON por modelo, 8 direcciones, 12 fps de salida, lienzo 512 × 512).
- **Longitud del cuerpo (perro):** distancia del pecho a la grupa, sin cabeza ni cola.
- **Primer fotograma del reposo:** el fotograma de origen inicial de la animación «reposo»; en él se miden las alturas.
- **Altura de referencia del jugador:** 2 tiles nominales.
- **Salto entre fotogramas:** diferencia media absoluta de RGB, ponderada por alfa, entre dos fotogramas de la misma animación y dirección.
- **Revisión manual:** juicio del dueño del producto sobre lo que no se puede medir (aspecto del pelo y las plumas, movimiento «sutil y reconocible», cabeza que llega al suelo). El CI solo comprueba lo medible.

## Requisitos funcionales
### Modelos
- RF-1: EL SISTEMA debe generar por script, sin intervención manual en Blender, un modelo de perro border collie adulto: cuerpo, cabeza, orejas, patas, cola y pelo, con el pelaje clásico blanco y negro.
- RF-2: EL SISTEMA debe generar por script un modelo de gallina adulta: cuerpo, cabeza con cresta y barbillas, pico, alas, patas y cola, con plumaje de un solo color natural. «Un solo color» admite variación de luminosidad, no de tono.
- RF-3: EL SISTEMA debe generar los modelos de forma repetible: dos ejecuciones dan la misma geometría y los mismos materiales, con semilla fija también para las partículas del pelo y de las plumas.
- RF-4: EL SISTEMA no debe versionar los archivos de modelo generados; solo los scripts y los manifiestos (como el modelo de prueba de la spec 006).

### Estilo (guía de estilo)
- RF-5: CUANDO se renderiza cada modelo, EL SISTEMA debe mostrar luz, sombra y textura en todos sus volúmenes: ninguna parte es un relleno de color liso. El CI lo comprueba con la medida de uniformidad de RF-19; el aspecto del pelo (mechones que siguen la dirección del cuerpo, mezcla de pelo claro y oscuro) y de las plumas (solapadas) es de revisión manual.
- RF-6: EL SISTEMA debe resolver el borde de cada modelo sin contorno negro: el borde es el propio pelo o pluma. El CI comprueba que no hay un contorno oscuro uniforme (RF-19).
- RF-7: EL SISTEMA debe usar colores naturales con la luz neutra de la plantilla; la hora del día y la estación se aplican en el juego. Ningún píxel del cuerpo puede ser (0, 0, 0) ni (255, 255, 255); en la gallina, el tono del plumaje varía como máximo dentro de la tolerancia de «un solo color».
- RF-8: EL SISTEMA debe dar a cada modelo proporciones naturales, sin cabezas grandes ni cuerpos de cápsula, huevo o bola (nada de aspecto de juguete). En el perro: cabeza = 0,35 ± 0,05 de la longitud del tronco (entre 0,30 y 0,40; proporción real del border collie); patas, del codo al suelo, entre el 50 % y el 60 % de la altura a la cruz.

### Tamaño y escala
- RF-9: EL SISTEMA debe construir los modelos a escala real con 1 unidad = 1 tile y con alturas en proporción a la del jugador (2 tiles nominales): perro, altura a la cruz ≈ 30 % (0,6 tiles); gallina de pie, cresta incluida, ≈ 25 % (0,5 tiles); tolerancia ± 5 puntos porcentuales (perro entre 0,5 y 0,7 tiles; gallina entre 0,4 y 0,6 tiles). Las alturas se miden en el primer fotograma del reposo.
- RF-10: CUANDO se exporta cada modelo, EL SISTEMA debe dejar todos sus fotogramas dentro del lienzo de 512 × 512 sin tocar el borde, y con el origen en el centro de la base (el contrato del artista de la spec 006).
- RF-11: EL SISTEMA debe copiar la regla de escala de los animales a docs/gdd.md, sección 13, fila «Tamaño del jugador»: «Escala de los animales respecto al jugador: perro, altura a la cruz ≈ 30 %; gallina de pie, cresta incluida, ≈ 25 % (tolerancia ± 5 puntos).»

### Animaciones
- RF-12: EL SISTEMA debe incluir para el perro las animaciones reposo, caminar y correr, y para la gallina reposo, caminar y comer. Todas en bucle y en el sitio (el modelo no se desplaza), y con el salto del último fotograma al primero dentro del límite de RF-20.
- RF-13: EL SISTEMA debe construir las animaciones a 24 fps de origen, con estas duraciones y una tolerancia de ± 1 fotograma de origen: perro, reposo 2 s (24 fotogramas de salida), caminar 0,8 s (10) y correr 0,67 s (8); gallina, reposo 2 s (24), caminar 0,8 s (10) y comer 1 s (12), a 12 fps de salida.
- RF-14: EL SISTEMA debe animar el reposo con un movimiento sutil y reconocible (respiración y cola o cabeza en el perro; cabeceo y respiración en la gallina) y «comer» de la gallina como picoteo hacia el suelo, con el cuerpo inclinado y la cabeza llegando al suelo. Es de revisión manual.
- RF-15: EL SISTEMA debe hacer que la zancada del perro case con las velocidades de `controls_rules` (caminar 3 tiles/s, correr 5 tiles/s) con un margen del 10 %, para que los pies no patinen. Para la gallina, ver dudas abiertas.

### Exportación y CI
- RF-16: EL SISTEMA debe describir cada modelo con un manifiesto válido para la herramienta de la spec 006: perro de tipo «dog» y gallina de tipo «farm_animal», ambos con 8 direcciones, lienzo 512 y la pasada de sombra desactivada (el juego dibuja una sombra suave aparte; la optimización de la sombra renderizada es QUER-383).
- RF-17: EL SISTEMA debe mantener el trabajo del modelo de prueba de la spec 006, y exportar cada modelo nuevo en su propio trabajo de CI, solo cuando cambian su script, su manifiesto o la herramienta de exportación. Cada trabajo publica como artefactos los atlas PNG, el JSON, los renders sin recortar, el registro y las láminas de revisión.
- RF-18: SI la exportación o una comprobación de un modelo falla, ENTONCES EL SISTEMA debe fallar el trabajo con el motivo en el registro y subir igualmente la salida y el registro, marcados como fallidos (como en la spec 006).
- RF-19: EL SISTEMA debe comprobar en el CI, tras exportar cada modelo, lo medible de las imágenes: fotogramas y direcciones esperados; ningún fotograma toca el borde; pivote en el centro; ningún píxel del cuerpo puro negro ni puro blanco; ausencia de contorno oscuro uniforme; ningún volumen con color casi uniforme (varianza de luminancia mínima por regiones); y proporciones y alturas de RF-8 y RF-9 en los límites indicados. Los umbrales numéricos se fijan en el plan, y el dueño del producto los revisa antes de aprobarlo.
- RF-20: EL SISTEMA debe comprobar en el CI, para cada animación en bucle y cada dirección, que el salto del último fotograma al primero no supera 1,5 veces el mayor salto entre dos fotogramas consecutivos de esa animación.
- RF-21: EL SISTEMA debe configurar el render para que no se repita el halo de ruido de la sombra: eliminación de ruido con OpenImageDenoise, fireflies limitados y semilla fija, también para las partículas del pelo.
- RF-22: EL SISTEMA debe medir el tiempo del primer render con pelo y fijar el límite de tiempo de los trabajos en el plan; SI es excesivo, ENTONCES se bajan las muestras o la densidad del pelo.
- RF-23: EL SISTEMA debe registrar el tamaño en MB y en píxeles de cada atlas de cada modelo en el resumen del trabajo.
- RF-24: EL SISTEMA debe tener tests de pytest de las partes puras de estas comprobaciones y de las láminas, con la cobertura mínima de la herramienta; los scripts de modelado se verifican en el CI con Blender (principio 7 de la constitución).

### Revisión de arte
- RF-25: CUANDO el CI termina en verde, EL SISTEMA debe dejar disponibles, por cada modelo, una lámina PNG con las 8 direcciones del primer fotograma de cada animación, a tamaño real del juego (256 px por tile) y con una barra de referencia de 2 tiles (la altura del jugador); una lámina con las dos especies juntas; y un GIF por animación y dirección. Las láminas llevan una sombra elíptica provisional bajo cada animal para valorar si los pies flotan.
- RF-26: EL SISTEMA debe hacer que en la dirección «s» se vea la cara de cada animal en la lámina; la orientación del frente se comprueba además en las comprobaciones de escena de la spec 006.
- RF-27: SI la revisión manual rechaza un modelo, ENTONCES se retocan los scripts y se repite la exportación, con un máximo de 3 rondas de retoque. La aprobación del dueño del producto queda como comentario en QUER-33, con la versión de Blender y el commit de la herramienta; la spec no pasa a «implementada» hasta que ambos modelos estén aprobados.

## Requisitos no funcionales
- RNF-1: Determinismo: con el mismo Blender y la misma configuración, dos exportaciones dan el mismo JSON y los mismos píxeles (como exige la spec 006).
- RNF-2: Duración: cada trabajo de exportación cabe en su límite de tiempo, que se fija en el plan tras medir el primer render con pelo (estimación de partida sin medir: unos 336 renders del perro y 368 de la gallina).
- RNF-3: Los scripts y comprobaciones nuevos de tools/ siguen la constitución: código y comentarios en inglés, tests propios, sin dependencias nuevas sin aprobación.
- RNF-4: Cada atlas respeta el máximo de 2048 × 2048 px; el presupuesto de memoria por zona (256 MB) se mide en la spec de integración.

## Casos límite
- El pelo o las plumas dejan huecos o se atraviesan al girar en alguna de las 8 direcciones: la revisión manual mira las 8, no solo la de frente.
- El pelo en Cycles puede costar mucho más de lo previsto, o dar ruido en las puntas (alfa parcial, fireflies): RF-21 y RF-22 lo acotan; si no basta, se baja la densidad.
- Un salto entre el último y el primer fotograma de un bucle se ve como un tirón: RF-20 lo mide.
- Correr con 8 fotogramas a 12 fps es corto: la revisión manual valida la zancada y, si hace falta, se alarga la duración con aprobación.
- Una animación que desplaza el modelo incumple el contrato «en el sitio»: la exportación aborta (error de validación de la spec 006).
- La duración exacta de 0,8 s no cae en un número entero de fotogramas de origen a 24 fps (19,2): se admiten 19 o 20 (± 1).
- El perro con la cabeza gacha al correr o la gallina picoteando pueden tocar el borde del lienzo: la comprobación de borde de RF-19 se hace en todas las animaciones.
- Sin sombra renderizada, los pies pueden parecer flotar: la lámina lleva una sombra elíptica provisional para valorarlo.

## Fuera de alcance
- Integrar los sprites en el juego, medir memoria y fps en un móvil y validar la calidad en el motor (QUER-152 y spec de integración, que cierra QUER-33).
- Otros pelajes del border collie, otros colores de la gallina, otras razas, especies, edades y las animaciones restantes.
- La sombra renderizada por fotograma y su optimización (QUER-383).
- Retratos, sonidos de los animales y cualquier cambio en lib/.
- Cambios en la herramienta de exportación de la spec 006, salvo: los ajustes de render de RF-21 (eliminación de ruido y límite de fireflies en la configuración), los trabajos de CI nuevos y los scripts de comprobación y de láminas de esta spec.

## Criterios de finalización
- Ambos modelos se generan por script y se exportan en el CI con las 3 animaciones y las 8 direcciones cada uno.
- Todas las comprobaciones de RF-19 y RF-20 pasan en el CI y la cobertura de la herramienta sigue en el mínimo.
- Los atlas respetan 2048 × 2048 px y su tamaño queda registrado.
- El dueño del producto aprueba por escrito las láminas y los GIF de ambos modelos contra la guía de estilo, en un comentario de QUER-33 con la versión de Blender y el commit de la herramienta (máximo 3 rondas de retoque).
- docs/gdd.md, sección 13, recoge la escala de los animales (RF-11).
- El reviewer da VEREDICTO: APROBADO y el CI está en verde.

## Dudas abiertas
- Resuelta (5 dic): el «caminar» del perro es un trote (2,4 tiles por ciclo a 3 tiles/s en 0,8 s; 3,3 tiles a 5 tiles/s en 0,67 s), natural junto a una persona. Decisión del 8 dic: 2 ciclos por clip y patas que además de girar desde la cadera se deslizan, y la velocidad es el recorrido del pie apoyado entre la duración del apoyo (no entre el ciclo entero); el recorrido sale de unos 0,62 tiles al caminar y 0,68 al correr. La spec de integración debe revisar las velocidades del jugador: 3 tiles/s son unos 2,5 m/s si el jugador mide 2 tiles (≈ 1,70 m).
- La gallina no tiene velocidad definida en `controls_rules`: su comprobación de zancada queda sin cifra hasta que exista.
- Los umbrales numéricos de RF-19 y RF-20 están en el plan y el dueño del producto los revisa antes de aprobarlo.
