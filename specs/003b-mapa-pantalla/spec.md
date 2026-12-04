# Spec 003b — Mapa en pantalla
Estado: aprobada

Parte de la spec 003 (dividida en 003a y 003b el 3 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/Mapa/spec.md).
Jira: QUER-34; QUER-154 (carga y ordenación por profundidad) y QUER-155 (colisiones, en pantalla). GDD: secciones 5, 13 y 15.
Dependencias: requiere 003a integrada en develop (reglas, entidades, validador, casos de uso y mapa de prueba) y la pantalla de prueba de 001.

## Contexto y objetivo
Segunda de dos partes. Dibuja el mapa de prueba de 003a en el emulador, con lo que está más cerca de la cámara delante de lo que está más lejos, y deja un objeto de prueba que el equipo arrastra para comprobar a mano el orden de dibujado y las colisiones. Incluye la pantalla de error del mapa, el acceso desde la pantalla de prueba y todo el cableado solo para el sabor dev.

Resultado visible: en dev, un botón en la pantalla de prueba abre el mapa de 12 × 12 tiles entero; arrastrando el objeto de prueba pasa por delante y por detrás de la casa y del árbol y se detiene ante lo bloqueado. En prod no hay nada de esto.

## Usuarios
- Autores de mapas: ven su mapa en el juego tal como lo dibujaron.
- Equipo de desarrollo: comprueba a mano el orden de dibujado y las colisiones antes de que exista el jugador.
- Jugador (indirecto): todas las zonas del juego dependerán de este mecanismo.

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
- RF-2. CUANDO se abre el mapa de prueba, EL SISTEMA lo dibuja en vista isométrica, con cada tile como un rombo de 128 × 64 px lógicos y cada capa y cada objeto en la misma posición en que están dibujados en Tiled.
- RF-3. EL SISTEMA mostrará el mapa de prueba entero con la cámara fija, sin desplazar ni girar la vista, de modo que ninguna parte del mapa quede fuera de la pantalla en horizontal con relaciones de aspecto de 16:9 a 20:9.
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
- RF-14. CUANDO el objeto de prueba intenta entrar en una zona bloqueada, EL SISTEMA lo detiene en el borde de esa zona: no la atraviesa, ni en diagonal ni arrastrando el dedo muy deprisa.
- RF-15. CUANDO el objeto de prueba roza una zona bloqueada y el movimiento tiene una parte que no choca, EL SISTEMA lo desliza por esa parte libre en lugar de dejarlo parado.
- RF-16. EL SISTEMA tratará los límites del mapa como zona bloqueada: el objeto de prueba no sale del mapa.

### Mapas no válidos (QUER-153)
- RF-19. DONDE el sabor sea dev, SI el mapa no es válido, ENTONCES EL SISTEMA mostrará una pantalla de error con el archivo, la capa y el motivo de cada problema.
- RF-20. DONDE el sabor sea prod, SI el mapa no es válido, ENTONCES EL SISTEMA mostrará la pantalla de error genérica, sin detalles técnicos.

## Requisitos no funcionales
- RNF-1. Rendimiento: 60 fps con el mapa de prueba dibujado y el objeto de prueba en movimiento, medido en modo profile en el emulador (objetivo de la sección 15 del GDD).
- RNF-2. Carga: el mapa de prueba se abre en menos de 2 segundos (objetivo de carga de zona de la sección 15 del GDD).
- RNF-3. Textos: los textos visibles nuevos están en español e inglés con las mismas claves y caben con el texto al 150 %. Los de la pantalla de error genérica siguen los límites de docs/tono-y-personajes.pdf; los de las herramientas de dev no tienen límite de longitud.
- RNF-4. Cobertura de tests: mínimo 80 % en dominio y 60 % global, con el comprobador ya bloqueante en la integración continua.

## Casos límite
- Dos objetos con la base a la misma altura: el orden es siempre el mismo (RF-10).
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
- Todos los RF de esta parte tienen test automático o comprobación manual en el emulador en horizontal (sabor dev).
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura por encima de 80 % en dominio y de 60 % global.
- En el emulador, sabor dev: el mapa de prueba se ve entero y bien dibujado; el objeto de prueba, arrastrado, pasa por delante y por detrás de la casa y del árbol con el orden correcto; se detiene ante las zonas bloqueadas, desliza por el lado libre y no sale del mapa; sale a 60 fps en modo profile.
- Un mapa roto muestra en dev el archivo, la capa y el motivo, y en prod el error genérico.
- El sabor prod no ofrece el mapa de prueba ni el objeto de prueba (test del grafo de imports de `main_prod`).
- El archivo del mapa se abre y se puede editar en Tiled.

## Dudas abiertas
Ninguna. Se mantienen los supuestos aprobados en la spec maestra (3 dic 2026):
- El mapa de prueba se abre solo en el sabor dev, con un acceso desde la pantalla de prueba, y prod no lo muestra.
- La base del objeto de prueba mide unos 0,5 tiles de ancho.
- Desarrollo dibuja el mapa de prueba, con tiles y objetos de ejemplo sencillos, hasta que haya arte de entorno.

El tile del archivo de Tiled mide 256 × 128 px, que son 128 × 64 lógicos (cambio aprobado al planificar).
