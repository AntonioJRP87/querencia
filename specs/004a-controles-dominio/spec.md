# Spec 004a — Controles y cámara: dominio
Estado: implementada

Parte de la spec 004 (dividida en 004a y 004b el 3 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/004-controles-camara/spec.md), que sigue siendo la referencia.
Sincronizada el 4 dic 2026 con el cambio de la maestra (spec 005): hueco del botón de acción como interfaz, RF-5, RF-18 y RF-40. Las tareas no se reabren: el cambio de código va en el plan de la 005.
Sincronizada el 9 dic 2026 con el cambio de velocidades de la maestra (RF-9 y RF-34: caminar 1,6, correr 3,5 y regreso del perro 4 tiles/s). Las tareas no se reabren: el cambio de datos y de tests va en el plan de la 008.
Jira: QUER-35 (156, 157, 158) y QUER-36 (159, 160), en el dominio. GDD: secciones 5, 8, 12 y 19.5.
Dependencias: requiere 001, 002 y 003 integradas en develop. La spec 004b (el juego y la pantalla) depende de esta.

## Contexto y objetivo
Primera de dos partes. Entrega, **sin dibujar nada en pantalla**, la lógica de los controles y de la cámara: reglas de diseño, mapas escalonados y zona transitable en el dominio (con los cambios en el código de la spec 003), clasificación del dedo, joystick y movimiento, camino más corto (A*), destino de un toque, perro de prueba y cámara con su zona central y sus límites.

Resultado visible: ninguno en el emulador. Se comprueba con tests (con mapas de ejemplo en texto) y con los tests de CI de datos y de capas. Con esto, 004b puede construir el juego y la pantalla sin tocar la lógica.

## Usuarios
Los de la spec maestra: equipo de desarrollo y diseño, y el jugador (indirecto).

## Definiciones
- **Mapa grande de prueba:** mapa de 48 columnas por 36 filas de tiles, rectangular en pantalla, con arte provisional y obstáculos, solo del sabor dev. Es distinto del mapa de prueba de 12 × 12 de la spec 003, que no se toca. No es una zona del juego.
- **Jugador de prueba:** el objeto de prueba de la spec 003 haciendo de jugador. Provisional: se sustituirá por el jugador real.
- **Perro de prueba:** segundo objeto de prueba, distinto del jugador de prueba, que hace de perro. Provisional: se sustituirá por el perro real.
- **Inclinación del joystick:** distancia del mando al centro de la base, de 0 % (en reposo) a 100 % (en el borde de la base).
- **Caminar y correr:** los dos estados de movimiento del jugador. Correr es más rápido que caminar.
- **Ruta de «tocar para ir»:** camino que el jugador recorre solo hasta el punto tocado.
- **Zona central:** rectángulo centrado en la pantalla que ocupa el 50 % del ancho y el 50 % del alto del lienzo.
- **Mantener o arrastrar:** el dedo lleva apoyado 200 ms o más, o se ha alejado más de 8 dp del punto donde se apoyó. Es lo que hace aparecer el joystick.
- **Toque corto:** el dedo se levanta antes de 200 ms sin haberse alejado más de 8 dp (en línea recta) del punto donde se apoyó. Con exactamente 200 ms ya es mantener; con exactamente 8 dp sigue siendo un toque corto (mantener o arrastrar es más de 8 dp).
- **Zona transitable:** parte del mapa grande por donde pueden moverse el jugador de prueba y el perro de prueba.
- **Borde no transitable:** franja decorativa (árboles o maleza de prueba) que rodea la zona transitable y que no se puede pisar. Se dibuja, pero nadie entra en ella.
- **Rectángulo de cámara:** el rectángulo, alineado con la pantalla, dentro del cual puede estar lo que muestra la cámara. Está entero dentro de la parte dibujada del mapa (zona transitable más borde), de modo que nunca muestra vacío, y contiene toda la zona transitable.
- **Lado del joystick:** izquierda (por defecto) o derecha. El joystick aparece en la mitad inferior de ese lado.
- **Hueco del botón de acción:** zona de 96 × 96 dp en la esquina inferior del lado contrario al joystick, reservada para el botón de acción de la spec 005. Es interfaz, no suelo: lo que se toca dentro del hueco entero (no solo dentro del círculo del botón) no cuenta como un toque en el suelo.
- **Gesto de movimiento:** el que mueve al jugador de prueba: manejar el joystick o «tocar para ir». Pulsar un botón de la interfaz, como el de acción, no lo es.

## Requisitos funcionales
### Joystick flotante (QUER-156)

- RF-1. CUANDO el jugador mantiene o arrastra el dedo en la mitad inferior del lado del joystick, EL SISTEMA muestra el joystick centrado en el punto donde apoyó el dedo (no donde estaba al cumplirse la condición), con la base de 112 dp y el mando de 48 dp. Un toque corto no lo muestra (RF-40).
- RF-2. MIENTRAS el dedo se mueve sobre el joystick, EL SISTEMA desplaza el mando siguiendo el dedo sin salir de la base, y mueve al jugador de prueba en la dirección del mando, en cualquiera de las direcciones de la pantalla, no solo en las 4 u 8 principales.
- RF-3. CUANDO el jugador levanta el dedo, EL SISTEMA detiene al jugador de prueba y deja el joystick en reposo con el 40 % de opacidad, en la posición de reposo del lado elegido.
- RF-4. SI el dedo se apoya fuera de la mitad inferior del lado del joystick, ENTONCES EL SISTEMA no muestra el joystick y no mueve al jugador de prueba.
- RF-5. MIENTRAS un dedo maneja el joystick, EL SISTEMA ignora cualquier otro dedo que toque el suelo (no lo trata como «tocar para ir»), pero no ignora uno que toque el hueco del botón de acción: ese dedo es una pulsación de la interfaz, aunque haya un dedo en el joystick.

### Caminar y correr

- RF-6. MIENTRAS la inclinación del joystick es menor del 50 %, EL SISTEMA mueve al jugador de prueba en estado «caminar».
- RF-7. MIENTRAS la inclinación del joystick es del 50 % o más, EL SISTEMA mueve al jugador de prueba en estado «correr», más rápido que caminar.
- RF-8. EL SISTEMA mantiene el estado de movimiento (parado, caminar o correr) del jugador de prueba como un dato propio, separado del joystick, de modo que más adelante correr pueda consumir energía sin cambiar el joystick. En esta spec correr no consume nada.
- RF-9. EL SISTEMA define las velocidades de caminar y de correr como valores ajustables por el equipo de diseño sin tocar el código. Sus valores de partida son 1,6 tiles/s al caminar y 3,5 tiles/s al correr (cambio del 9 dic 2026; docs/gdd.md, sección 6).

### Lado del joystick

- RF-10. EL SISTEMA coloca el joystick por defecto en la mitad inferior izquierda.
- RF-12. CUANDO el joystick está a la derecha, EL SISTEMA lo coloca en la mitad inferior derecha y deja libre el hueco de la esquina inferior izquierda para el botón de acción, sin colocar ahí nada más.
- RF-13. CUANDO el joystick está a la izquierda, EL SISTEMA deja libre el hueco de la esquina inferior derecha para el botón de acción.
- RF-14. EL SISTEMA respeta la zona segura de la sección 19.0 del GDD (32 dp a izquierda y derecha, 8 dp arriba y abajo) para la posición de reposo del joystick, y cada control mide al menos 48 × 48 dp.

### Tocar para ir (QUER-157)

- RF-15. CUANDO el jugador toca un punto libre y alcanzable del suelo, EL SISTEMA mueve al jugador de prueba hasta ese punto por el camino más corto que rodee las zonas bloqueadas, caminando.
- RF-16. CUANDO el jugador de prueba llega al punto, EL SISTEMA lo detiene.
- RF-17. CUANDO el jugador toca el suelo con una ruta en curso, EL SISTEMA descarta la ruta anterior y sigue la nueva.
- RF-18. CUANDO el jugador mantiene o arrastra el dedo en la zona del joystick con una ruta en curso, EL SISTEMA cancela la ruta y pasa a mandar el joystick. Un toque corto en esa zona no manda el joystick: sustituye la ruta por la nueva (RF-17, RF-40). EL SISTEMA aplica siempre el último gesto de movimiento. Pulsar el botón de acción no es un gesto de movimiento: no cancela la ruta ni el joystick, ni sustituye la ruta.
- RF-19. SI el punto tocado está dentro de una zona bloqueada o no se puede alcanzar, ENTONCES EL SISTEMA lleva al jugador de prueba al punto libre alcanzable más cercano al toque y lo detiene allí.
- RF-20. SI el punto tocado está sobre un objeto del mapa (casa, árbol, animal), ENTONCES EL SISTEMA calcula el punto libre más cercano junto a ese objeto, de modo que al llegar el objeto quede delante del jugador de prueba.
- RF-21. SI no existe ningún camino posible hacia el punto ni hacia un punto cercano, ENTONCES EL SISTEMA no mueve al jugador de prueba y registra el motivo para el equipo, sin mostrar ningún mensaje al jugador.
- RF-22. SI el toque cae fuera del mapa, ENTONCES EL SISTEMA lo ignora y el jugador de prueba sigue como estaba.
- RF-23. MIENTRAS el jugador de prueba sigue una ruta, EL SISTEMA no lo hace atravesar zonas bloqueadas ni salir del mapa (las mismas colisiones que con el joystick).
- RF-40. SI el jugador apoya el dedo en la mitad inferior del lado del joystick y lo levanta con un toque corto, ENTONCES EL SISTEMA lo trata como «tocar para ir» al punto tocado (RF-15 a RF-23) y no muestra el joystick. Un toque corto en la mitad inferior del lado contrario o en cualquier otra parte del suelo es «tocar para ir» como cualquier otro, salvo dentro del hueco del botón de acción: los toques sobre el hueco (apoyar, mantener, arrastrar o toque corto) no son «tocar para ir» ni muestran el joystick, tampoco cuando el botón aún no existe, y no mueven al jugador de prueba.

### Cámara (QUER-159, QUER-160)

- RF-24. MIENTRAS el jugador de prueba se mueve, EL SISTEMA desplaza la cámara hacia el punto que sigue (por defecto, el 75 % de la posición del jugador de prueba y el 25 % de la del perro de prueba) con un ligero retraso: la cámara se queda un poco por detrás y lo alcanza, sin saltos bruscos entre una imagen y la siguiente.
- RF-25. CUANDO el jugador de prueba se detiene, EL SISTEMA termina de centrarlo en un máximo de 1 segundo.
- RF-26. EL SISTEMA no muestra nunca nada fuera del rectángulo de cámara: la cámara se detiene cuando el borde de lo visible llega a un lado del rectángulo (no cuando lo hace su centro), aunque el jugador de prueba siga avanzando. Puede mostrar el borde no transitable, pero nunca el vacío, tampoco en las cuatro esquinas del mapa.
- RF-27. MIENTRAS la cámara no esté detenida en un límite del rectángulo de cámara, EL SISTEMA mantiene al jugador de prueba y al perro de prueba dentro de la zona central, también cuando el jugador corre.
- RF-28. MIENTRAS la cámara esté detenida en un límite del rectángulo de cámara, EL SISTEMA permite que el jugador de prueba se desplace hacia ese borde de la pantalla, pero siempre completamente a la vista.
- RF-29. CUANDO se abre el mapa grande de prueba, EL SISTEMA coloca la cámara ya centrada en el jugador de prueba, sin recorrido inicial desde otra posición.
- RF-30. CUANDO cambia el tamaño o la relación de aspecto del lienzo (de 16:9 a 21:9), EL SISTEMA mantiene el tamaño de los elementos y amplía el mundo visible, y conserva los límites del mapa.

### Objetos de prueba (QUER-156 a 160)

- RF-32. EL SISTEMA dibuja el mapa grande de prueba de 48 columnas por 36 filas de tiles (rectangular en pantalla), con obstáculos bloqueados suficientes (al menos uno que obligue a rodearlo y un paso estrecho) para comprobar las rutas, con arte provisional y con un borde no transitable (árboles o maleza de prueba) lo bastante ancho para que toda la zona transitable quepa dentro del rectángulo de cámara. El borde es fino (de 2 tiles o menos de ancho en cada lado) y la zona transitable ocupa al menos el 70 % del mapa.
- RF-34. MIENTRAS el jugador de prueba se mueve o está parado, EL SISTEMA mantiene al perro de prueba siguiéndolo a una distancia de entre 2 y 3 tiles, sin ningún otro comportamiento propio.
- RF-35. EL SISTEMA no permite que el perro de prueba atraviese zonas bloqueadas ni salga del mapa.


## Requisitos no funcionales
- RNF-4. Cálculo de rutas: la ruta más larga posible en el mapa grande se calcula sin que se note ninguna pausa (sin bajar de 60 fps).
- RNF-8. Los valores de juego (velocidades, retraso de la cámara, umbral de caminar y correr, distancia del perro de prueba, el peso del perro en el punto que sigue la cámara) son ajustables por diseño sin tocar el código.

## Casos límite
Los de la spec maestra (specs/004-controles-camara/spec.md, sección «Casos límite»); cada uno se comprueba en la parte donde está su lógica o su pantalla.

## Fuera de alcance
Lo de la spec maestra, y además lo que es de la otra parte.

## Criterios de finalización
- Cada RF de esta parte tiene su test automático (éxito, error y vacío); el tiempo se inyecta (el `dt` de los fotogramas, sin reloj).
- Los mapas isométricos (el de 12 × 12) siguen validándose y moviéndose como antes.
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura dentro de los mínimos (80 % domain, 60 % global).
- El grafo de `main_prod` no alcanza nada nuevo de esta parte que sea solo de dev.
- Jira: las subtareas se mueven cuando se cierre la spec 004 entera (QUER-35 y QUER-36 pasan a Listo al terminar 004b).

## Dudas abiertas
Ninguna.
