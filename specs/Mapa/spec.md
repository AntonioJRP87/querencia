# Spec 003 — Mapa isométrico
Estado: aprobada

> **Dividida el 3 dic 2026 en dos specs** (14 tareas eran demasiadas para una rama): **003a — Mapa cargado y validado** (`specs/003a-mapa-cargado/`: RF-1, 4, 13 a 18 y 21) y **003b — Mapa en pantalla** (`specs/003b-mapa-pantalla/`: RF-2, 3, 5 a 12, 14 a 16, 19 y 20). Esta spec y su plan siguen siendo la referencia común; las tareas viven en cada parte.

Jira: QUER-34 (subtareas QUER-153, QUER-154 y QUER-155). GDD: secciones 5 y 13.
Dependencias: la plantilla de render isométrico (QUER-31) fija el tile y la cámara; la pantalla de prueba de la spec 001 sirve de punto de entrada.

## Contexto y objetivo
El mundo de Querencia es un mapa isométrico: granja, pradera, bosque y pueblo. Antes de dibujar esas zonas hay que comprobar que el equipo puede hacer un mapa en Tiled y verlo en el juego tal como lo dibujó, con lo que está más cerca delante de lo que está más lejos y con los obstáculos que bloquean el paso.

Esta primera versión no construye ninguna zona real. Carga un **mapa de prueba pequeño, de 12 × 12 tiles, que cabe entero en la pantalla**, con arte provisional y la cámara fija. Su valor es demostrar tres cosas con un mapa hecho en Tiled: se dibuja, se ordena bien en profundidad y bloquea el paso donde debe. Con eso, las zonas reales (spec posteriores) se construyen solo con diseño de mapas, sin tocar código.

Como todavía no hay jugador ni joystick, en el sabor dev hay un objeto de prueba que el equipo arrastra por el mapa para comprobar a mano el orden de dibujado y las colisiones.

## Usuarios
- Autores de mapas del equipo: dibujan los mapas en Tiled y necesitan verlos en el juego sin pedir cambios de código.
- Equipo de desarrollo: construye la jugabilidad encima del mapa y necesita que el orden de dibujado y las colisiones sean fiables.
- Jugador (indirecto): no ve el mapa de prueba, pero todas las zonas del juego dependerán de este mecanismo.

## Historias de usuario
- HU-1. Como autor de mapas, quiero crear un mapa isométrico en Tiled y verlo en el juego tal como lo dibujé, para construir las zonas del mundo sin tocar código. (QUER-153)
- HU-2. Como jugador, quiero que lo que está más cerca de mí se dibuje delante y lo que está más lejos detrás, para que el mundo se vea coherente en isométrico. (QUER-154)
- HU-3. Como autor de mapas, quiero definir en Tiled por dónde no se puede pasar, para que los obstáculos se respeten sin programarlos aparte. (QUER-155)
- HU-4. Como desarrollador, quiero arrastrar un objeto de prueba por el mapa en el emulador, para comprobar a mano el orden de dibujado y las colisiones antes de que exista el jugador. (QUER-154 y QUER-155)
- HU-5. Como desarrollador, quiero que un mapa mal hecho se detecte pronto y con un mensaje claro, para no descubrirlo en manos de un jugador. (QUER-153)

## Definiciones
- **Mapa de prueba:** el mapa de 12 × 12 tiles, con arte provisional, que sirve para comprobar el mecanismo. No es una zona del juego.
- **Tile:** rombo isométrico de 128 × 64 px lógicos. En el archivo del mapa de Tiled, y en su arte, mide el doble (256 × 128 px).
- **Base de un objeto:** el punto, o la huella, con la que el objeto apoya en el suelo. Define dónde está el objeto y cuánto se acerca a la cámara.
- **Delante y detrás:** un objeto está delante de otro cuando su base está más cerca de la cámara, es decir, más abajo en la pantalla.
- **Zona bloqueada:** forma (rectángulo o polígono) dibujada en la capa de colisiones del mapa. Ningún objeto puede entrar en ella.
- **Objeto de prueba:** objeto provisional, solo del sabor dev, que el equipo arrastra por el mapa. No es el jugador.

## Requisitos funcionales

### Mapa de prueba y carga (QUER-153)
- RF-1. EL SISTEMA incluirá un mapa de prueba de 12 × 12 tiles con arte provisional que contenga: suelo; al menos un objeto alto (una casa) y uno bajo (un árbol) que se puedan rodear; una zona bloqueada rectangular y otra con forma de polígono; y un camino libre que permita pasar por delante y por detrás de los objetos.
- RF-2. CUANDO se abre el mapa de prueba, EL SISTEMA lo dibuja en vista isométrica, con cada tile como un rombo de 128 × 64 px lógicos y cada capa y cada objeto en la misma posición en que están dibujados en Tiled.
- RF-3. EL SISTEMA mostrará el mapa de prueba entero con la cámara fija, sin desplazar ni girar la vista, de modo que ninguna parte del mapa quede fuera de la pantalla en horizontal con relaciones de aspecto de 16:9 a 20:9.
- RF-4. EL SISTEMA tomará del archivo del mapa todo lo que se dibuja y todo lo que bloquea, de modo que mover o añadir un objeto o una forma en Tiled cambie el juego sin tocar código.
- RF-5. DONDE el sabor sea dev, EL SISTEMA ofrecerá abrir el mapa de prueba desde la pantalla de prueba.
- RF-6. DONDE el sabor sea prod, EL SISTEMA no ofrecerá abrir el mapa de prueba ni incluirá el objeto de prueba.

### Orden de dibujado (QUER-154)
- RF-7. EL SISTEMA dibujará cada objeto del mapa y el objeto de prueba ordenados por la posición de su base: el que tenga la base más cerca de la cámara se dibuja delante.
- RF-8. CUANDO el objeto de prueba pasa por detrás de un objeto del mapa, EL SISTEMA lo dibuja tapado por ese objeto en la parte que se solapa; y CUANDO pasa por delante, lo dibuja encima.
- RF-9. MIENTRAS el objeto de prueba se mueve, EL SISTEMA mantendrá el orden correcto en cada imagen: ninguna imagen muestra delante lo que debe estar detrás.
- RF-10. SI dos objetos tienen la base a la misma altura, ENTONCES EL SISTEMA los dibuja siempre en el mismo orden, sin alternarlo entre una imagen y la siguiente.
- RF-11. DONDE el sabor sea dev, EL SISTEMA mostrará un objeto de prueba provisional sobre el mapa de prueba.
- RF-12. DONDE el sabor sea dev, MIENTRAS el equipo arrastra el dedo por la pantalla, EL SISTEMA moverá el objeto de prueba siguiendo el dedo, sin salirse del mapa ni atravesar lo bloqueado.

### Colisiones (QUER-155)
- RF-13. EL SISTEMA tomará las zonas bloqueadas de los rectángulos y polígonos dibujados en la capa de colisiones del mapa.
- RF-14. CUANDO el objeto de prueba intenta entrar en una zona bloqueada, EL SISTEMA lo detiene en el borde de esa zona: no la atraviesa, ni en diagonal ni arrastrando el dedo muy deprisa.
- RF-15. CUANDO el objeto de prueba roza una zona bloqueada y el movimiento tiene una parte que no choca, EL SISTEMA lo desliza por esa parte libre en lugar de dejarlo parado.
- RF-16. EL SISTEMA tratará los límites del mapa como zona bloqueada: el objeto de prueba no sale del mapa.

### Mapas no válidos (QUER-153)
- RF-17. CUANDO se carga un mapa, EL SISTEMA comprueba que es isométrico, que el tile del archivo mide 256 × 128 px (128 × 64 lógicos), que tiene las capas de suelo, de objetos y de colisiones, que todas las imágenes que usa existen y, en el mapa de prueba, que el punto donde empieza el objeto de prueba no está bloqueado.
- RF-18. SI el mapa no cumple alguna comprobación o su archivo no se puede leer, ENTONCES EL SISTEMA no lo dibuja, no se juega con él y registra el error con todos los problemas encontrados.
- RF-19. DONDE el sabor sea dev, SI el mapa no es válido, ENTONCES EL SISTEMA mostrará una pantalla de error con el archivo, la capa y el motivo de cada problema.
- RF-20. DONDE el sabor sea prod, SI el mapa no es válido, ENTONCES EL SISTEMA mostrará la pantalla de error genérica, sin detalles técnicos.
- RF-21. SI algún mapa del juego no cumple las comprobaciones, ENTONCES EL SISTEMA hará fallar un test de la comprobación automática, bloqueando la integración.

## Requisitos no funcionales
- RNF-1. Rendimiento: 60 fps con el mapa de prueba dibujado y el objeto de prueba en movimiento, medido en modo profile en el emulador (objetivo de la sección 15 del GDD).
- RNF-2. Carga: el mapa de prueba se abre en menos de 2 segundos (objetivo de carga de zona de la sección 15 del GDD).
- RNF-3. Textos: los textos visibles nuevos están en español e inglés con las mismas claves y caben con el texto al 150 %. Los de la pantalla de error genérica siguen los límites de docs/tono-y-personajes.pdf; los de las herramientas de dev no tienen límite de longitud.
- RNF-4. Cobertura de tests: mínimo 80 % en dominio y 60 % global, con el comprobador ya bloqueante en la integración continua.

## Casos límite
- Dos objetos con la base a la misma altura: el orden es siempre el mismo (RF-10).
- Un mapa con la capa de colisiones vacía es válido: solo bloquean los límites del mapa. Un mapa sin objetos también.
- Dos zonas bloqueadas que se solapan: se tratan como una sola.
- Una zona bloqueada más pequeña que el objeto de prueba bloquea igualmente.
- Una zona bloqueada que cruza el límite del mapa: no deja huecos por los que se pueda salir.
- Esquinas: el objeto de prueba no se queda atascado al rozar la esquina de una zona bloqueada, sino que sigue por el lado libre (RF-15).
- Arrastrar el dedo fuera del mapa o fuera de la pantalla: el objeto de prueba se queda en el borde del mapa.
- Arrastrar el dedo a gran velocidad por encima de una zona bloqueada fina: no la atraviesa (RF-14).
- Pantalla de otra proporción (de 16:9 a 20:9): el mapa se ve entero y sin deformarse (RF-3).
- Capa o imagen que falta, archivo roto, tile del archivo que no mide 256 × 128 o mapa no isométrico: no se dibuja el mapa y se informa (RF-17 a RF-20).

## Fuera de alcance
- La cámara que sigue al jugador y el desplazamiento de la vista (QUER-36).
- El joystick, tocar para ir y el jugador real (QUER-35), animales, vecinos y fauna.
- Las zonas reales del mundo: Granja y cabaña (48 × 36), Pradera (96 × 64), Bosque y río (64 × 64) y Pueblo (64 × 48).
- El cambio de zona, el fundido y la carga de varias zonas.
- El color de la hora del día y de la estación sobre el mapa.
- Los tiles animados (agua, hierba, fuego).
- Los objetos con comportamiento: entradas a edificios, puertas y cosas que se pueden tocar o usar.
- Las sombras de objetos y el arte final de los tiles.
- La pantalla del mapa del mundo (pantalla 19.9 del GDD).
- La búsqueda de caminos y las colisiones entre seres vivos.

## Criterios de finalización
- Todos los RF tienen un test automático o una comprobación manual en el emulador en horizontal (sabor dev).
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura por encima de 80 % en dominio y de 60 % global.
- En el emulador, sabor dev: el mapa de prueba se ve entero y bien dibujado; el objeto de prueba, arrastrado, pasa por delante y por detrás de la casa y del árbol con el orden correcto; se detiene ante las zonas bloqueadas, desliza por el lado libre y no sale del mapa; sale a 60 fps en modo profile.
- Un mapa roto muestra en dev el archivo, la capa y el motivo, y en prod el error genérico; un mapa inválido hace fallar la integración continua.
- El sabor prod no ofrece el mapa de prueba ni el objeto de prueba.

## Dudas abiertas
Ninguna. Al aprobar la spec (3 dic 2026) se aceptaron los supuestos con los que se había redactado:
- El mapa de prueba se abre solo en el sabor dev, con un acceso desde la pantalla de prueba, y prod no lo muestra (RF-5 y RF-6).
- La base del objeto de prueba mide unos 0,5 tiles de ancho, ya que el jugador mide aproximadamente 1 tile de ancho (GDD, sección 13).
- Desarrollo dibuja el mapa de prueba, con tiles y objetos de ejemplo sencillos, hasta que haya arte de entorno.

Cambio aprobado al planificar (3 dic 2026): el tile del archivo de Tiled mide 256 × 128 px, que son 128 × 64 lógicos. Afecta a la definición de tile, a RF-17 y a los casos límite; el resto de la spec no cambia.
