# Spec 003a — Mapa cargado y validado
Estado: aprobada

Parte de la spec 003 (dividida en 003a y 003b el 3 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/Mapa/spec.md).
Jira: QUER-34; QUER-153 entera, la regla de colisiones de QUER-155 y la proyección de QUER-154. GDD: secciones 5 y 13.
Dependencias: requiere 001 y 002 integradas en develop. La spec 003b (el mapa en pantalla) depende de esta.

## Contexto y objetivo
Primera de dos partes. Entrega el mecanismo para tener un mapa de Tiled cargado, entendido y vigilado, **sin dibujar nada en pantalla**: las reglas del mapa, la proyección isométrica, la regla de movimiento con colisiones, el validador, la lectura del archivo, el repositorio y un mapa de prueba de 12 × 12 tiles con un test de integración continua que lo valida.

Resultado visible: ninguno en el emulador. Se comprueba con tests y con el test de CI que lee los mapas del disco y falla si alguno no es válido. Con esto, 003b puede dibujar el mapa y mover el objeto de prueba sin tocar la lógica.

## Usuarios
- Autores de mapas: dibujan los mapas en Tiled y necesitan que se validen solos.
- Equipo de desarrollo: construye el dibujo y la jugabilidad encima de una lectura y unas colisiones fiables.

## Historias de usuario
- HU-1. Como autor de mapas, quiero crear un mapa isométrico en Tiled y verlo en el juego tal como lo dibujé, para construir las zonas del mundo sin tocar código. (QUER-153)
- HU-3. Como autor de mapas, quiero definir en Tiled por dónde no se puede pasar, para que los obstáculos se respeten sin programarlos aparte. (QUER-155)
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
- RF-4. EL SISTEMA tomará del archivo del mapa todo lo que se dibuja y todo lo que bloquea, de modo que mover o añadir un objeto o una forma en Tiled cambie el juego sin tocar código.

### Colisiones (QUER-155)
- RF-13. EL SISTEMA tomará las zonas bloqueadas de los rectángulos y polígonos dibujados en la capa de colisiones del mapa.
- RF-14. CUANDO el objeto de prueba intenta entrar en una zona bloqueada, EL SISTEMA lo detiene en el borde de esa zona: no la atraviesa, ni en diagonal ni arrastrando el dedo muy deprisa.
- RF-15. CUANDO el objeto de prueba roza una zona bloqueada y el movimiento tiene una parte que no choca, EL SISTEMA lo desliza por esa parte libre en lugar de dejarlo parado.
- RF-16. EL SISTEMA tratará los límites del mapa como zona bloqueada: el objeto de prueba no sale del mapa.

### Mapas no válidos (QUER-153)
- RF-17. CUANDO se carga un mapa, EL SISTEMA comprueba que es isométrico, que el tile del archivo mide 256 × 128 px (128 × 64 lógicos), que tiene las capas de suelo, de objetos y de colisiones, que todas las imágenes que usa existen y, en el mapa de prueba, que el punto donde empieza el objeto de prueba no está bloqueado.
- RF-18. SI el mapa no cumple alguna comprobación o su archivo no se puede leer, ENTONCES EL SISTEMA no lo dibuja, no se juega con él y registra el error con todos los problemas encontrados.
- RF-21. SI algún mapa del juego no cumple las comprobaciones, ENTONCES EL SISTEMA hará fallar un test de la comprobación automática, bloqueando la integración.

Nota: en esta parte «el objeto de prueba» de RF-14 a RF-16 es cualquier objeto que se mueve por el mapa (se comprueba la regla con tests). El objeto de prueba visible, que se arrastra con el dedo, llega en 003b.

## Requisitos no funcionales
- RNF-4. Cobertura de tests: mínimo 80 % en dominio y 60 % global, con el comprobador ya bloqueante en la integración continua.

## Casos límite
- Un mapa con la capa de colisiones vacía es válido: solo bloquean los límites del mapa. Un mapa sin objetos también.
- Dos zonas bloqueadas que se solapan: se tratan como una sola.
- Una zona bloqueada más pequeña que el objeto de prueba bloquea igualmente.
- Una zona bloqueada que cruza el límite del mapa: no deja huecos por los que se pueda salir.
- Esquinas: el objeto de prueba no se queda atascado al rozar la esquina de una zona bloqueada, sino que sigue por el lado libre (RF-15).
- Arrastrar el dedo a gran velocidad por encima de una zona bloqueada fina: no la atraviesa (RF-14).
- Capa o imagen que falta, archivo roto, tile del archivo que no mide 256 × 128 o mapa no isométrico: no se dibuja el mapa y se informa (RF-17 a RF-20).

## Fuera de alcance
- Dibujar el mapa, el orden de dibujado y la cámara (003b).
- El objeto de prueba, el arrastre, la ruta y el botón para abrir el mapa, y la pantalla de error (003b).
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
- Todos los RF de esta parte tienen test automático.
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura por encima de 80 % en dominio y de 60 % global.
- `flutter pub get` instala las dos dependencias nuevas y ningún otro paquete cambia.
- El test de CI de mapas pasa con el mapa de prueba, comprueba los elementos de RF-1 y falla con una copia rota, con archivo, capa y motivo.
- `map_rules.json` se valida como el resto de datos de diseño.
- La regla de movimiento cubre pared, deslizamiento, esquinas, saltos largos, límites y formas solapadas.

## Dudas abiertas
Ninguna. Se mantienen los supuestos aprobados en la spec maestra (3 dic 2026):
- El mapa de prueba se abre solo en el sabor dev, con un acceso desde la pantalla de prueba, y prod no lo muestra.
- La base del objeto de prueba mide unos 0,5 tiles de ancho.
- Desarrollo dibuja el mapa de prueba, con tiles y objetos de ejemplo sencillos, hasta que haya arte de entorno.

El tile del archivo de Tiled mide 256 × 128 px, que son 128 × 64 lógicos (cambio aprobado al planificar).
