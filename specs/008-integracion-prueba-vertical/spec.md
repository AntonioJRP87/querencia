# Spec 008 — Integración de la prueba vertical: perro y gallina en el juego, medición y lienzo del jugador
Estado: implementada

Jira: QUER-152 «Integrar y medir memoria y fps» (subtarea de QUER-33, «Prueba vertical: perro adulto y gallina en el juego»; épica QUER-2). QUER-33 solo se cierra con esta spec. GDD: secciones 6 (velocidades), 13 (arte, cámara, escala, atlas) y 15 (rendimiento y memoria). Dependencias: spec 007 (modelos exportados), specs 004 y 005 (mapa grande, controles, perro de prueba, botón de acción; con el cambio de velocidades del 9 dic 2026) y spec 006 (herramienta de exportación).
Revisada el 9 dic 2026 tras la clarificación: el cómo (compilaciones, formatos, herramientas, arquitectura) pasa al plan; el apartado «Decisiones para el plan» recoge lo que el dueño del producto ya resolvió.

## Contexto y objetivo
La spec 007 dejó dos modelos 3D, el perro border collie y la gallina, exportados como atlas PNG y un JSON por modelo (8 direcciones, 12 fotogramas por segundo, sin sombra). Todavía no están en el juego: el mapa grande de pruebas usa un jugador y un perro provisionales. QUER-33 pide una validación de calidad, peso en memoria y fps **antes de producir el resto** del arte: producir las ~19 animaciones del jugador, los vecinos y los demás animales solo tiene sentido si el coste real cabe en los objetivos del GDD (60 fps con hasta 30 animales, memoria de texturas por zona de 256 MB o menos, carga de zona en menos de 2 segundos, instalación de 500 MB o menos).

Esta spec tiene tres partes:
1. **Integrar** el perro y la gallina reales en el mapa grande de pruebas: sprites de 8 direcciones y animaciones leídos del arte exportado, con la cámara isométrica, y hasta 30 animales en escena para medir con la carga del GDD.
2. **Medir** fps, tiempo de carga, memoria y peso, y compararlos con los objetivos; solo se informa, no se aplica ninguna optimización sin aprobación.
3. **Ajustar lo que la integración destapa**: el perro debe exportarse de nuevo para casar con las velocidades nuevas (que fijan las specs 004 y 005 y el GDD, sección 6, desde el 9 dic 2026: jugador caminando a 1,6 tiles/s y corriendo a 3,5, y perro de regreso a 4); y el lienzo de 1024 píxeles que necesitará el jugador de 2 tiles, con un jugador de prueba simple.

Resultado visible: en la versión de desarrollo, en el mapa grande, el perro real sigue al jugador y camina, corre y descansa sin patinar; las gallinas deambulan, caminan y picotean; un contador en pantalla enseña fps y memoria; un jugador de prueba humanoide sustituye al provisional; y hay un informe de medición con la comparación contra el GDD.

## Usuarios
- El equipo de desarrollo y arte, que decide con datos si el pipeline de sprites cabe en un móvil antes de producir el resto del arte.
- El dueño del producto, que revisa en su móvil el aspecto de los animales y del jugador de prueba, aprueba el informe y mide los fps con su móvil.
- El jugador (indirecto): de estos números depende que el juego vaya fluido en móviles de gama media.

## Historias de usuario
- HU-1. Como dueño del producto, quiero ver al perro y a la gallina animados dentro del juego con la cámara isométrica para validar su calidad en contexto, no solo en láminas.
- HU-2. Como equipo de desarrollo, quiero un informe con fps, memoria, carga y peso medidos para saber si el pipeline cabe en los objetivos antes de producir el resto del arte.
- HU-3. Como jugador, quiero que el perro y las gallinas se muevan sin que sus pies patinen para que el mundo parezca real.
- HU-4. Como equipo de arte, quiero que la herramienta exporte lienzos de 1024 píxeles sin pasos manuales para poder producir al jugador de 2 tiles.

## Definiciones
- **Mapa grande, jugador de prueba (provisional), perro de prueba, hueco del botón de acción:** los de las specs 004 y 005.
- **Velocidades de referencia:** las de docs/gdd.md, sección 6, y las specs 004 y 005: jugador caminando 1,6 tiles/s, corriendo 3,5 tiles/s, perro de regreso 4 tiles/s. Esta spec solo remite a ellas.
- **Modelo exportado:** el conjunto de atlas PNG y JSON que la herramienta de la spec 006 produce para un modelo.
- **Animal en escena:** el perro o una gallina dibujados en el mapa grande. El jugador de prueba no cuenta como animal.
- **Velocidad nominal de una animación:** la velocidad de suelo para la que se exportó (perro: caminar 1,6 y correr 4 tiles/s; gallina: la de su caminar, que sale de su zancada).
- **Rumbo:** la dirección del vector de movimiento real de un animal, medida en pantalla.
- **Memoria de texturas:** la estimación ancho × alto × 4 bytes de todo lo cargado en la escena (tilesets, atlas e interfaz).
- **p95 del tiempo de fotograma:** el tiempo por debajo del cual está el 95 % de los fotogramas de una captura.
- **Jugador de prueba humanoide de 2 tiles:** un modelo simple del tamaño del jugador (2 tiles de alto, sin arte final) que solo sirve para comprobar el lienzo de 1024 y medir su coste.

## Requisitos funcionales
### Arte en el juego
- RF-1: EL SISTEMA debe incluir versionados en el repositorio los atlas y el JSON del perro y de la gallina producidos por la herramienta de exportación, con una nota que diga con qué commit de la herramienta y con qué ejecución del CI se generaron, y la herramienta no debe escribir en la carpeta de arte de la app por sí sola: el arte entra solo mediante una PR.
- RF-2: CUANDO se dibuja un sprite, EL SISTEMA debe usar 1 píxel de sprite = 0,5 píxeles lógicos (los sprites se renderizan al doble), con zoom 1 y suavizado bilineal, y debe redondear la posición al píxel físico para que no tiemblen.
- RF-3: EL SISTEMA debe leer el JSON de cada modelo y dibujar cada fotograma desde su atlas sin recorte ni escalado adicionales, con el pivote del fotograma sobre el punto del suelo del animal.
- RF-4: EL SISTEMA debe elegir la dirección de cada animal por su rumbo en pantalla, a partir de su vector de movimiento real, con 8 sectores de 45° centrados en s, sw, w, nw, n, ne, e y se, y con 10° de histéresis: el animal solo cambia de sector cuando su rumbo pasa 10° del límite con el sector que tiene. MIENTRAS el animal está parado, EL SISTEMA debe conservar la última dirección.
- RF-5: EL SISTEMA debe avanzar las animaciones a 12 fotogramas por segundo en bucle: en el perro, reposo, caminar y correr; en la gallina, reposo, caminar y comer.
- RF-6: MIENTRAS el juego está en segundo plano o en pausa, EL SISTEMA no debe avanzar las animaciones; CUANDO vuelve, EL SISTEMA debe reiniciar los temporizadores del deambular de las gallinas.
- RF-7: EL SISTEMA debe dibujar bajo cada animal una sombra elíptica de ancho el 70 % del ancho de su cuerpo y de alto el 35 % del ancho de su cuerpo, con el 35 % de opacidad, el borde suave y el tono de sombra de la guía de estilo (nunca negro puro), en el suelo y debajo de todos los actores.
- RF-8: EL SISTEMA debe ordenar en profundidad los animales y los objetos del mapa con la misma regla de la spec 003 (la base del objeto o del animal); en caso de empate, por la coordenada x y después por el identificador.
- RF-9: EL SISTEMA no debe dibujar los animales que quedan fuera de la vista (con un margen de 1 tile), pero su lógica debe seguir ejecutándose.

### Animación y movimiento
- RF-10: EL SISTEMA debe elegir la animación de cada animal por su velocidad real: reposo por debajo de 0,1 tiles/s; caminar desde 0,1 tiles/s hasta el punto medio entre las velocidades nominales de caminar y de correr de ese animal; correr por encima de ese punto. La gallina no tiene correr: por encima de 0,1 tiles/s camina.
- RF-11: EL SISTEMA debe reproducir cada animación a una velocidad igual a la velocidad real entre la nominal, limitada entre 0,8 y 1,2, para que los pies no patinen a velocidades intermedias.
- RF-12: EL SISTEMA debe hacer que la zancada de cada animación case con su velocidad nominal con un margen del 10 %, comparando cada animal con su propia animación y no con la velocidad del jugador.
- RF-13: EL SISTEMA debe tomar las velocidades del jugador y del regreso del perro de los datos de diseño de las specs 004 y 005, y la comprobación de zancada de la herramienta de exportación debe leerlas de ahí; CUANDO cambian esos datos, EL SISTEMA debe lanzar la exportación y las comprobaciones del perro.
- RF-14: EL SISTEMA debe exportar de nuevo el perro con un caminar para 1,6 tiles/s y un correr para 4 tiles/s, y pasar la comprobación de zancada de la spec 007 con esas velocidades.
- RF-15: CUANDO el perro vuelto a exportar está en el CI, EL SISTEMA debe dejar disponibles sus láminas y GIF para una revisión de arte del dueño del producto antes de darlo por bueno. Es un trámite aparte de la revisión de la spec 007, con un máximo de 3 rondas de retoque.

### Integración en el mapa grande
- RF-16: DONDE la app es de desarrollo, EL SISTEMA debe sustituir en el mapa grande al perro de prueba por el perro real, conservando el comportamiento de la spec 004 (con las velocidades nuevas: sigue al jugador a 2-3 tiles y vuelve a 4 tiles/s si se queda atrás, sin atravesar obstáculos) y el botón «Acariciar» de la spec 005.
- RF-17: DONDE la app es de desarrollo, EL SISTEMA debe poner en el mapa grande un número ajustable de gallinas, de 0 a 29, que aparecen solo en casillas libres, que no se solapan entre sí ni con el perro ni con el jugador, y cuyo deambular es: reposo de 2 a 6 s, caminar a un punto libre y visible a 3 tiles como máximo, y comer de 1 a 3 s, con probabilidades 50 %, 30 % y 20 %.
- RF-18: EL SISTEMA debe mover a las gallinas en línea recta hacia puntos visibles y libres, sin búsqueda de caminos, con un máximo de un recálculo cada 2 segundos, y con una velocidad de caminar ajustada a su zancada.
- RF-19: EL SISTEMA debe tomar de los datos de diseño, no del código, el número de gallinas, los tiempos y probabilidades de su deambular, su distancia máxima y su velocidad.
- RF-20: SI falta un atlas o un JSON, o el JSON no tiene el formato «1», las animaciones del perro (reposo, caminar, correr) o de la gallina (reposo, caminar, comer) en las 8 direcciones, ENTONCES EL SISTEMA debe mostrar un error de configuración que nombre el modelo y lo que falta, no una pantalla en blanco.
- RF-21: DONDE la app es de producción, EL SISTEMA no debe contener el arte de prueba (perro, gallina y jugador de prueba humanoide) ni la escena de gallinas, y el CI debe comprobarlo con el paquete de producción.
- RF-22: EL SISTEMA debe precargar el arte durante la pantalla de carga; SI la carga pasa de 2 segundos, ENTONCES EL SISTEMA lo debe informar, sin que falle nada.
- RF-23: CUANDO el jugador sale del mapa grande, EL SISTEMA debe liberar el arte cargado; tras 3 ciclos de abrir y cerrar el mapa, la memoria de texturas cargada (la estimación de las definiciones) debe volver a ±10 % de la inicial; la memoria del proceso solo se informa (decisión del 10 dic 2026).

### Medición
- RF-24: DONDE la app es de desarrollo, EL SISTEMA debe mostrar en pantalla, de forma que se pueda ocultar, los fps actuales, el tiempo de fotograma, el número de animales en escena y la memoria de texturas cargada, con sus textos en español y en inglés.
- RF-25: EL SISTEMA debe dejar en el repositorio un informe de medición con cuatro escenas: 1 animal (solo el perro), 10, 20 y 30 animales (el perro más 29 gallinas), todos a la vista, con el jugador quieto en el centro y la cámara fija. Cada escena se captura en modo de rendimiento (profile), con 5 s de calentamiento, 20 s de captura y 3 repeticiones, e informa de la media y del p95 del tiempo de fotograma, separando lógica y dibujo.
- RF-26: EL SISTEMA debe medir los fps en el emulador Pixel (modo profile) y informar del p95 del tiempo de fotograma en la escena de 30 animales frente al objetivo de ≤ 16,6 ms, indicando que el emulador no es referencia de un móvil real; SI el emulador da dos modos de fotograma (con y sin espera al refresco de pantalla), ENTONCES EL SISTEMA debe informar de cada pasada y dejar la medición en un móvil físico de gama media como pendiente. La memoria se mide aparte en un entorno de pruebas controlado.
- RF-27: EL SISTEMA debe informar de la memoria de texturas (la estimación de las definiciones, de todo lo cargado en la escena) y compararla con los 256 MB del GDD; informar, sin criterio, de la memoria del proceso; informar del tiempo de carga frente a los 2 segundos del GDD; y del peso del arte en disco y del paquete de instalación frente a los 500 MB.
- RF-28: SI una medida no cumple su objetivo, ENTONCES EL SISTEMA debe incluir en el informe opciones para cumplirlo (por ejemplo menos fotogramas, menos tamaño de atlas, compresión, carga bajo demanda) con su efecto estimado, sin aplicar ninguna sin aprobación del dueño del producto.
- RF-29: EL SISTEMA debe incluir en el informe una estimación, con el tamaño medido del perro, del peor caso del GDD (30 animales, 8 vecinos, el jugador y la fauna), solo como informe.

### Jugador de prueba humanoide (lienzo de 1024)
- RF-30: EL SISTEMA debe poder exportar, con la herramienta y sin pasos manuales, un jugador de prueba humanoide de 2 tiles de alto con reposo, caminar y correr, con lienzo de 1024 píxeles: sin elementos pegados al borde, pivote en el centro del lienzo, atlas de 2048 × 2048 como máximo, y pasando solo las comprobaciones genéricas de la spec 007 (bordes, color, bucles y zancada), no las de altura de las especies.
- RF-31: DONDE la app es de desarrollo, EL SISTEMA debe usar el jugador de prueba humanoide en el mapa grande en lugar del jugador provisional, y el informe debe incluir su coste medido en el emulador Pixel (tiempo de lógica y dibujo, y memoria de texturas); el coste de GPU del lienzo de 1024 px queda como pendiente de un móvil físico de gama media si el emulador no permite aislarlo.
- RF-32: EL SISTEMA debe dejar disponible, para la revisión del dueño del producto, una lámina con el jugador de prueba, el perro y la gallina juntos a escala frente a una barra de 2 tiles.

### Revisión
- RF-33: EL SISTEMA no debe dar por terminada esta spec sin la aprobación por escrito del dueño del producto del aspecto de los animales y del jugador de prueba en el juego, como comentario en QUER-33.

## Requisitos no funcionales
- RNF-1: Sin dependencias nuevas, salvo aprobación previa (constitución, principio 1). El modo de rendimiento y adb se permiten como herramientas externas.
- RNF-2: La lógica de rumbo, dirección, elección de animación y deambular está en el dominio; la carga del arte devuelve fallos tipados; el juego solo dibuja y reproduce (constitución, principios 3 y 4).
- RNF-3: Todo texto visible nuevo (contador, errores con el nombre del modelo) está en español e inglés.
- RNF-4: Los tiempos se miden con el tiempo del motor y un cronómetro inyectado; nada de leer la hora del sistema fuera de la zona de tiempo (constitución, principio 4).
- RNF-5: Las medidas del informe se pueden repetir: el informe dice cómo se midió cada cifra y con qué configuración (modo de compilación, dispositivo, versión, repeticiones).
- RNF-6: El contador de medición no cambia de forma apreciable lo que mide: su coste se anota en el informe.
- RNF-7: Los tests de dominio llegan al 80 % de cobertura o más y la global se mantiene en el 60 % o más.

## Casos límite
- Un animal parado: conserva su última dirección; un animal cuyo rumbo está en el límite entre dos sectores no parpadea (histéresis de 10°).
- Un animal que cambia de animación a mitad de un ciclo: no se ve un salto ni un fotograma vacío.
- 30 animales todos a la vista: es el peor caso de la medición y la escena que debe cumplir el criterio de 16,6 ms.
- El perro acompaña al jugador que corre a 3,5 tiles/s: su correr (nominal 4) se reproduce a 0,875 de velocidad y sus pies no patinan.
- Una gallina sin punto libre visible: se queda en reposo y lo registra, no se queda en bucle.
- Una gallina en el borde de la vista: no se dibuja pero sigue su lógica; al entrar en la vista no aparece de golpe en otro sitio.
- El juego vuelve del segundo plano tras mucho tiempo: los temporizadores de las gallinas se reinician; las animaciones no dan un salto.
- Abrir y cerrar el mapa 3 veces: la memoria vuelve a ±10 % de la inicial.
- Un atlas que no carga en un móvil con poca memoria: error de configuración visible, no cierre de la app.
- Un JSON de otro formato o sin alguna animación: se rechaza con su error (RF-20).
- Reexportar el perro cambia los nombres de fotograma: el juego solo usa el JSON, nunca nombres fijos de archivo.
- Cambian los datos de velocidad: el CI relanza la exportación del perro y su comprobación de zancada.
- Los artefactos del CI han caducado (7 días): se relanza el trabajo de exportación para obtener el arte.
- El jugador de prueba de 2 tiles es 4 veces más caro en píxeles que un animal de 512: el informe lo mide aparte.
- Un empate de profundidad entre dos animales: se desempata por x y luego por identificador.

## Fuera de alcance
- Modelos del jugador final, la niña, vecinos y el resto de animales; arte final; el sonido.
- Acciones reales con la gallina (comer, recoger huevos), ciclo de vida, necesidades o inteligencia: la gallina solo se anima y deambula.
- La sombra renderizada de los sprites (QUER-383): aquí la sombra es una elipse dibujada por el juego.
- Aplicar las optimizaciones propuestas (compresión, carga bajo demanda, menos fotogramas): solo se proponen.
- La medición en iOS y la certificación de los 60 fps en un móvil físico de gama media: el móvil del dueño del producto es demasiado antiguo para servir de referencia (decisión del 9 dic 2026); esta spec solo informa de las medidas del emulador Pixel y deja la medición en un móvil de gama media como pendiente.
- Mapas de producción y la carga por zona definitiva: se usa el mapa grande de pruebas.
- Cambiar las velocidades más allá de los valores fijados por las specs 004 y 005 y el GDD.

## Criterios de finalización
- Se cumplen RF-1 a RF-33, cada uno con su test o, si no se puede automatizar, con su comprobación manual en horizontal, en la versión de desarrollo.
- `flutter analyze` sin avisos, `flutter test` en verde y la cobertura por encima de los mínimos; el CI de herramientas (pytest, trabajos de Blender y comprobación del paquete de producción) en verde.
- El perro vuelto a exportar pasa las comprobaciones de zancada con 1,6 y 4 tiles/s y el dueño del producto aprueba su revisión de arte.
- El informe de medición está en el repositorio, el dueño del producto lo ha revisado y ha decidido con él qué se hace con los objetivos que no se cumplan.
- El dueño del producto aprueba por escrito, como comentario en QUER-33, el aspecto de los animales y del jugador de prueba en el juego.
- La spec pasa a «implementada»; QUER-152 y QUER-33 pasan a Listo cuando se mergee la última PR de esta spec, con un comentario con el enlace al informe.

## Decisiones para el plan (resueltas el 9 dic 2026 por el dueño del producto)
Son el cómo; el plan las desarrolla sin reabrirlas.
- **Cambio de velocidades:** primero /sdd-change de las specs 004 y 005 y el GDD, sección 6 (hecho el 9 dic 2026, pendiente de aprobación). Esta spec solo remite a esos valores.
- **Arte en el repositorio:** un script baja los artefactos del CI y los sube a la carpeta de arte de la app en una PR; si han caducado se relanza el trabajo de exportación; la herramienta solo escribe en la app a través de esa PR. El filtro de rutas del CI de sprites incluye `assets/data/controls_rules.json` y la comprobación de zancada lee de ahí las velocidades (RF-13).
- **Producción sin arte de prueba:** un paso de CI compila el sabor prod en release y comprueba que el paquete no contiene el arte de prueba (RF-21).
- **Medición:** modo profile; fps y memoria en el emulador Pixel (informativos, no certifican un móvil real); memoria de texturas como ancho × alto × 4 de todo lo cargado; memoria del proceso con adb, solo informada; arte precargado durante la pantalla de carga.
- **Jugador de prueba humanoide:** simple, generado como el cuadrúpedo de prueba, con reposo, caminar y correr; lienzo de 1024 y tiempo máximo de 60 minutos en su trabajo del CI; sustituye al jugador provisional; solo comprobaciones genéricas.
- **Revisión:** máximo 3 rondas, como en la 007.
- **Arquitectura:** la carga de atlas y JSON va en data, con un caso de uso que devuelve Either<Failure, T>; el cálculo de rumbo y dirección va en domain; la reproducción de animaciones, en lib/game.
- **Tiempo:** tiempos medidos con el dt del motor y un cronómetro inyectado desde core/time; nada de DateTime.now().
- **core/:** aprobados de antemano los registros en core/di y el uso de AppLogger; cualquier otro cambio en core/ se pregunta antes.
- **Textos:** los del contador y los errores con el nombre del modelo, en ARB con parámetros.
- **Herramientas externas:** el modo profile y adb, sin dependencias nuevas.

## Riesgos anotados (sin resolver)
- La dirección inicial de un animal al aparecer no está definida (hasta que se mueva).
- La sombra del 35 % «de alto» se interpreta como el 35 % del ancho del cuerpo (relación 2:1 de la elipse); confirmar con el aspecto.
- La velocidad de caminar de la gallina sale de su zancada exportada, que hoy implica 0,29 tiles/s (muy lenta): puede quedar poco natural en el juego.
- El emulador Pixel pinta con una GPU emulada y a veces espera al refresco de pantalla (fotogramas de ~20 ms sin relación con el número de animales); por eso sus fps no certifican un móvil real. La temperatura y la carga del equipo anfitrión del emulador hacen variar las medidas entre repeticiones.
- Cambios de densidad de pantalla, giro del dispositivo y diferencias del emulador con el móvil real no se miden en esta spec.
- El peso del paquete de instalación depende de la variante y de las arquitecturas incluidas: el informe debe decir cuál pesó.
- El perro acompaña al jugador a 3,5 tiles/s con una animación de correr de nominal 4: el patinaje de 12,5 % que se evita con la velocidad de reproducción (RF-11) depende de que el límite 0,8–1,2 sea suficiente.
- Un jugador de prueba humanoide de 1024 de lienzo puede superar el tiempo de los trabajos de CI actuales; se fija 60 minutos pero no se ha medido.
