# Spec 004 — Controles y cámara
Estado: implementada

Cambio del 4 dic 2026 (spec 005, botón de acción): RF-5, RF-18 y RF-40 y la definición del hueco del botón de acción. Sincronizado en 004a, 004b y el plan; el cambio de código va en el plan de la spec 005.

Renombrada de «002-controles-camara» a 004-controles-camara porque ya existe specs/002-ci.
Jira: QUER-35 (joystick flotante y tocar para ir; subtareas QUER-156, 157, 158) y QUER-36 (cámara que sigue al jugador; subtareas QUER-159, 160), ambas dentro de QUER-3 (prototipo de controles y cámara). GDD: secciones 5, 8, 12 y 19.5.
Dependencias: requiere el mapa isométrico, el objeto de prueba y las colisiones de la spec 003 (integrada en develop).
Cambio del 9 dic 2026 (velocidades): caminar 1,6 tiles/s, correr 3,5 tiles/s y regreso del perro 4 tiles/s (RF-9, RF-34, casos límite y dudas resueltas); docs/gdd.md, sección 6. Aprobado por el dueño del producto; el cambio de datos y de tests va en el plan de la spec 008.

## Contexto y objetivo
Primer prototipo de cómo se mueve el jugador y cómo lo sigue la cámara. El jugador se mueve de dos maneras: con un joystick flotante abajo a la izquierda, o tocando un punto del suelo para ir hasta allí por el camino más corto. La cámara lo sigue con un ligero retraso, sin salirse del mapa, y mantiene al jugador y al perro cerca del centro de la pantalla.

Todavía no existen el jugador ni el perro reales, ni el HUD, ni la energía. Esta spec los sustituye por dos objetos de prueba provisionales, solo del sabor dev, y por un segundo mapa de prueba mucho mayor que la pantalla (48 × 36 tiles, como la zona «Granja y cabaña» del GDD), porque el mapa de 12 × 12 de la spec 003 cabe entero en pantalla y en él la cámara nunca se movería.

Por qué importa: es el 90 % de lo que el jugador hace en la partida. Si caminar o ir a un sitio se siente mal, nada de lo demás se disfruta. Y acertar ahora con el mecanismo permite sustituir los objetos de prueba por el jugador y el perro reales sin rehacer los controles.

Resultado visible: en dev, desde la pantalla de prueba se abre el mapa grande. El objeto de prueba que hace de jugador se mueve con el joystick que aparece bajo el pulgar o tocando el suelo; la cámara lo sigue con un ligero retraso, se detiene en los bordes del mapa, y un segundo objeto de prueba, que hace de perro, lo sigue a 2-3 tiles. En prod no hay nada de esto.

## Usuarios
- Equipo de desarrollo y diseño: prueba a mano los controles y la cámara antes de que existan el jugador y el perro.
- Jugador (indirecto): usará estos controles y esta cámara durante toda la partida.

## Historias de usuario
- HU-1. Como jugador, quiero un joystick que aparezca donde apoyo el pulgar, para moverme sin buscar un control fijo en la pantalla. (QUER-35)
- HU-2. Como jugador, quiero caminar con una inclinación suave y correr con una inclinación fuerte, para elegir el ritmo con un solo gesto. (QUER-35)
- HU-3. Como jugador, quiero tocar un punto del suelo y que mi personaje vaya hasta allí por el camino más corto, rodeando los obstáculos, para desplazarme con una sola mano y sin mantener el pulgar. (QUER-35)
- HU-4. Como jugador, quiero poder poner el joystick a la derecha, para jugar cómodamente si soy zurdo. (QUER-35)
- HU-5. Como jugador, quiero que la cámara me siga con un ligero retraso, para que el movimiento se sienta natural y no brusco. (QUER-36)
- HU-6. Como jugador, quiero ver siempre a mi personaje y a mi perro cerca del centro de la pantalla y que la cámara nunca muestre lo que hay fuera del mapa, para no perderlos de vista ni ver vacío. (QUER-36)
- HU-7. Como desarrollador, quiero un mapa de prueba grande y dos objetos de prueba claramente provisionales, para probar los controles y la cámara ahora y sustituirlos después por el jugador y el perro reales. (QUER-35 y QUER-36)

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
- RF-11. DONDE el sabor sea dev, EL SISTEMA ofrece un interruptor provisional para colocar el joystick a la izquierda o a la derecha. La opción definitiva irá en Ajustes, en una spec posterior.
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
- RF-41. CUANDO empieza una ruta de «tocar para ir», EL SISTEMA muestra una marca en el punto de destino que va a alcanzar el jugador de prueba (el punto libre ya resuelto según RF-19 y RF-20, no el punto exacto tocado si era imposible).
- RF-42. CUANDO el jugador de prueba llega al destino, o la ruta se cancela o se sustituye, EL SISTEMA retira la marca; si la ruta se sustituye, la nueva marca aparece en el nuevo destino. Nunca hay más de una marca a la vez, y no hay marca sin ruta en curso (tampoco si no existe camino, RF-21).

### Cámara (QUER-159, QUER-160)
- RF-24. MIENTRAS el jugador de prueba se mueve, EL SISTEMA desplaza la cámara hacia el punto que sigue (por defecto, el 75 % de la posición del jugador de prueba y el 25 % de la del perro de prueba) con un ligero retraso: la cámara se queda un poco por detrás y lo alcanza, sin saltos bruscos entre una imagen y la siguiente.
- RF-25. CUANDO el jugador de prueba se detiene, EL SISTEMA termina de centrarlo en un máximo de 1 segundo.
- RF-26. EL SISTEMA no muestra nunca nada fuera del rectángulo de cámara: la cámara se detiene cuando el borde de lo visible llega a un lado del rectángulo (no cuando lo hace su centro), aunque el jugador de prueba siga avanzando. Puede mostrar el borde no transitable, pero nunca el vacío, tampoco en las cuatro esquinas del mapa.
- RF-27. MIENTRAS la cámara no esté detenida en un límite del rectángulo de cámara, EL SISTEMA mantiene al jugador de prueba y al perro de prueba dentro de la zona central, también cuando el jugador corre.
- RF-28. MIENTRAS la cámara esté detenida en un límite del rectángulo de cámara, EL SISTEMA permite que el jugador de prueba se desplace hacia ese borde de la pantalla, pero siempre completamente a la vista.
- RF-29. CUANDO se abre el mapa grande de prueba, EL SISTEMA coloca la cámara ya centrada en el jugador de prueba, sin recorrido inicial desde otra posición.
- RF-30. CUANDO cambia el tamaño o la relación de aspecto del lienzo (de 16:9 a 21:9), EL SISTEMA mantiene el tamaño de los elementos y amplía el mundo visible, y conserva los límites del mapa.

### Objetos de prueba (QUER-156 a 160)
- RF-31. DONDE el sabor sea dev, EL SISTEMA ofrece abrir el mapa grande de prueba desde la pantalla de prueba, además del mapa de 12 × 12 que ya existe.
- RF-32. EL SISTEMA dibuja el mapa grande de prueba de 48 columnas por 36 filas de tiles (rectangular en pantalla), con obstáculos bloqueados suficientes (al menos uno que obligue a rodearlo y un paso estrecho) para comprobar las rutas, con arte provisional y con un borde no transitable (árboles o maleza de prueba) lo bastante ancho para que toda la zona transitable quepa dentro del rectángulo de cámara. El borde es fino (de 2 tiles o menos de ancho en cada lado) y la zona transitable ocupa al menos el 70 % del mapa.
- RF-33. DONDE el sabor sea dev, EL SISTEMA muestra el jugador de prueba y el perro de prueba, ambos con una marca visible que los identifica como provisionales, distinta entre sí, y diferente del aspecto de los objetos definitivos.
- RF-34. MIENTRAS el jugador de prueba se mueve o está parado, EL SISTEMA mantiene al perro de prueba siguiéndolo a una distancia de entre 2 y 3 tiles, sin ningún otro comportamiento propio. Cuando se ha quedado a más de 3 tiles, vuelve junto al jugador a 4 tiles/s, más rápido que correr para que siempre lo alcance (cambio del 9 dic 2026; docs/gdd.md, sección 6).
- RF-35. EL SISTEMA no permite que el perro de prueba atraviese zonas bloqueadas ni salga del mapa.
- RF-36. EL SISTEMA ordena en pantalla al jugador de prueba y al perro de prueba con los objetos del mapa con la misma regla de profundidad de la spec 003: lo más cercano a la cámara se dibuja delante.
- RF-37. DONDE el sabor sea dev, EL SISTEMA deja en el mapa de 12 × 12 el arrastre con el dedo como hasta ahora; en el mapa grande el objeto de prueba solo se mueve con el joystick y «tocar para ir».
- RF-38. DONDE el sabor sea prod, EL SISTEMA no incluye el mapa grande, ni los objetos de prueba, ni el interruptor del lado del joystick, ni el acceso desde la pantalla de prueba.

### Mapa no válido
- RF-39. SI el mapa grande de prueba no es válido, ENTONCES EL SISTEMA se comporta como con el mapa de 12 × 12: en dev, pantalla de error con el archivo, la capa y el motivo de cada problema.

## Requisitos no funcionales
- RNF-1. Rendimiento: 60 fps con el mapa grande, el joystick y la cámara en movimiento, medido en modo profile en el emulador.
- RNF-2. Carga: el mapa grande se abre en menos de 2 segundos (objetivo de carga de zona del GDD, sección 15).
- RNF-3. Respuesta: el joystick aparece en la imagen siguiente a cumplirse mantener o arrastrar, y el jugador empieza a moverse en esa misma imagen. La marca de destino aparece en la imagen siguiente a empezar la ruta.
- RNF-4. Cálculo de rutas: la ruta más larga posible en el mapa grande se calcula sin que se note ninguna pausa (sin bajar de 60 fps).
- RNF-5. Textos: los textos visibles nuevos (interruptor del lado, botón para abrir el mapa grande, etc.) están en español e inglés con las mismas claves, caben con el texto al 150 % y los de las herramientas de dev no tienen límite de longitud.
- RNF-6. Solo horizontal, con la zona segura y los tamaños táctiles de la sección 19.0 del GDD.
- RNF-7. Sustituibilidad: sustituir los objetos de prueba por el jugador y el perro reales no exige cambiar el joystick, «tocar para ir» ni la cámara.
- RNF-8. Los valores de juego (velocidades, retraso de la cámara, umbral de caminar y correr, distancia del perro de prueba, el peso del perro en el punto que sigue la cámara) son ajustables por diseño sin tocar el código.

## Casos límite
- El jugador apoya un segundo dedo en el suelo mientras el primero está en el joystick: el segundo se ignora (el joystick tiene un solo dedo). Si lo apoya en el hueco del botón de acción, no se ignora: es una pulsación de la interfaz y el joystick sigue como estaba.
- Un toque corto o largo en el hueco del botón de acción con una ruta en curso o con el joystick en uso: no cancela ni sustituye nada. Con el joystick a la derecha el hueco está abajo a la izquierda, y al cambiar de lado el hueco cambia con él.
- Un dedo que empieza en el hueco y sale de él: no se convierte en «tocar para ir» ni en joystick. Un dedo que empieza en el suelo y entra en el hueco sigue siendo un gesto del suelo hasta que se levanta.
- Un toque corto justo en el borde del hueco: dentro del rectángulo de 96 × 96 dp (bordes incluidos) es del hueco; fuera es del suelo.
- Toque corto en la zona del joystick (menos de 200 ms y 8 dp o menos): es «tocar para ir», no joystick (RF-40). Con 200 ms exactos ya es mantener y sale el joystick; con 8 dp exactos sigue siendo un toque corto, y con más de 8 dp es arrastre. Un temblor del dedo de 8 dp o menos no lo convierte en arrastre.
- Un dedo que se mueve más de 8 dp antes de los 200 ms: el joystick aparece enseguida, centrado donde se apoyó el dedo.
- Dos toques cortos seguidos: el segundo sustituye la ruta y la marca del primero.
- Una ruta en curso con la marca visible y el jugador la cancela con el joystick: la marca desaparece en esa misma imagen.
- La app pasa a segundo plano con una ruta en curso: al volver no queda ruta ni marca.
- El rectángulo de cámara es menor que lo visible en un eje (pantalla muy ancha): la cámara se centra en ese eje, sin mostrar vacío si el borde decorativo lo cubre.
- Un toque corto de «tocar para ir» seguido de otro antes de llegar: manda el último (RF-17).
- Un arrastre con un dedo que empieza en la mitad inferior del lado del joystick y sale de ella: el joystick sigue activo hasta que se levanta el dedo.
- El joystick en el borde de la base: el mando no sale de la base y la inclinación no pasa del 100 %.
- El jugador de prueba corre contra una pared: se detiene o se desliza por la parte libre, como en la spec 003; la cámara no se mueve si él no avanza.
- El punto tocado está sobre el propio jugador de prueba o a menos de medio tile: no se produce ningún movimiento visible y no se trata como error.
- Un hueco de 1 tile entre dos zonas bloqueadas: la ruta pasa si la base del jugador de prueba cabe; si no, se trata como inalcanzable (RF-19, RF-21).
- Giro de la pantalla o cambio de tamaño con el joystick o una ruta activa: la ruta y el joystick se conservan o se cancelan limpiamente, sin dejar al jugador de prueba moviéndose solo.
- El perro de prueba se queda encerrado o sin sitio libre a 2-3 tiles: se coloca en el punto libre más cercano.
- La app pasa a segundo plano con el dedo apoyado o con una ruta en curso: al volver, el jugador de prueba está parado y el joystick en reposo.
- El mapa grande se abre y se cierra varias veces seguidas: no quedan rutas, dedos ni cámaras de la sesión anterior.
- El jugador corre (3,5 tiles/s) y el perro está a más de 3 tiles: el perro lo alcanza a 4 tiles/s, solo 0,5 tiles/s más rápido, así que un perro muy rezagado tarda más en volver; nunca deja de alcanzarlo (cambio del 9 dic 2026).
- «Tocar para ir» camina a 1,6 tiles/s: las rutas largas del mapa grande tardan más que con los valores anteriores, que es el efecto buscado (cambio del 9 dic 2026).

## Fuera de alcance
- El jugador y el perro reales, su arte, su animación, su comportamiento propio (tumbarse, olfatear, menú rápido) y su sustitución por los objetos de prueba.
- El gasto de energía al correr (1 punto por minuto): llegará con la energía. Solo se deja preparado el estado «correr» (RF-8).
- El HUD completo: bandas superiores, barra de herramientas, botón de acción, avisos. Solo se reserva el hueco del botón de acción (RF-12, RF-13); el botón, su detección de objetivo y lo que pasa al pulsarlo son de la spec 005.
- La opción definitiva de joystick a la derecha en Ajustes y su guardado en el dispositivo: aquí solo hay un interruptor provisional en dev. Lo mismo para el tamaño del joystick (Pequeño, Normal, Grande), que la pantalla de Ajustes de docs/pantallas/20-ajustes-accesibilidad.png ya prevé: aquí el joystick tiene solo el tamaño del GDD (base de 112 dp).
- Interacción con objetos, animales y vecinos al tocar; los toques sobre ellos solo sirven para calcular la ruta (RF-20).
- Montar a caballo, velocidad según el terreno, energía agotada que ralentiza al jugador.
- La zancada y la animación del jugador y del perro reales a estas velocidades: son de la spec 008.
- Zoom de la cámara con los dedos, giro de la cámara o cambios de cámara en cinemáticas.
- Las zonas reales del juego (Granja y cabaña, Pradera, Bosque y río, Pueblo) y las transiciones entre ellas; el mapa grande es de prueba.
- Vibración o sonido en los controles, y animación de la marca de destino más allá de aparecer y desaparecer (el aspecto definitivo de la marca lo decide arte).
- Mandos físicos, teclado o ratón.
- Límites de cámara distintos por zona (la subtarea QUER-160 se cubre con los límites del mapa; por zona queda para cuando existan varias zonas).

## Criterios de finalización
- Cada RF tiene su comprobación: lo que se pueda, con tests automáticos; el resto, comprobación manual en el emulador en horizontal con el sabor dev.
- En el emulador en horizontal, con el mapa grande: el joystick aparece donde se toca; caminar con menos del 50 % y correr con más; tocar el suelo lleva al jugador de prueba por el camino más corto rodeando obstáculos; tocar una casa o un árbol deja al jugador junto a él; la cámara sigue con retraso, no enseña nada fuera del mapa y en los cuatro bordes y las cuatro esquinas del mapa se detiene; el perro de prueba lo sigue a 2-3 tiles; con el joystick a la derecha, el hueco de la izquierda queda libre.
- El mapa grande cumple la regla del borde: el rectángulo de cámara está entero dentro de lo dibujado y contiene toda la zona transitable. Se comprueba con un test automático sobre el archivo del mapa y a mano llevando al jugador de prueba a las cuatro esquinas del mapa: la cámara se detiene sin enseñar vacío y el jugador de prueba llega a verse junto al borde de la pantalla.
- Hay un test automático del toque corto frente a mantener, con el reloj inyectado: 199 ms sin pasar de 8 dp es «tocar para ir»; 200 ms, o más de 8 dp, es joystick.
- La marca aparece al empezar la ruta y desaparece al llegar, al cancelar y al sustituirla.
- Medido en modo profile en el emulador: 60 fps constantes y carga del mapa grande en menos de 2 s.
- En prod no hay mapa grande, ni objetos de prueba, ni interruptor, ni acceso.
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura dentro de los mínimos (80 % domain, 60 % global).
- Jira: QUER-35 y QUER-36 y sus subtareas (156-160) pasan a Listo tras mergear la PR.

## Dudas abiertas
Resueltas por el usuario (3 dic 2026), que aceptó todas las propuestas:
- Numeración: la spec pasa a 004-controles-camara.
- Valores de partida del prototipo, ajustables a mano (RF-9, RNF-8): caminar 3 tiles/s, correr 5 tiles/s, y la cámara alcanza al jugador parado en unos 0,3 s. **Cambio del 9 dic 2026** (aprobado por el dueño del producto): caminar 1,6 tiles/s, correr 3,5 tiles/s y velocidad de regreso del perro 4 tiles/s (antes 6); la cámara no cambia.
- Zona central: rectángulo del 50 % del ancho y del alto (RF-27).
- Segundo dedo: con un dedo en el joystick, otro dedo en el suelo se ignora (RF-5).
- Pantallas de referencia: ya convertidas a docs/pantallas/; el HUD (05-hud.png y 05-hud-21x9.png) coincide con la sección 19.5 en la posición del joystick abajo a la izquierda y del botón de acción abajo a la derecha.

- Cambios del 3 dic 2026, antes de pasar al plan: el mapa grande es escalonado (rectangular en pantalla) con un borde fino, no un rombo con un 16 % transitable (RF-26, RF-32, criterios); la cámara sigue un punto ponderado, 75 % jugador y 25 % perro (RF-24, RNF-8).

- Cambio del 4 dic 2026 (spec 005, a petición del usuario): RF-5, RF-18 y RF-40 y la definición del hueco del botón de acción, para que el botón sea interfaz y no suelo. Confirmado por el usuario: los toques sobre el hueco se ignoran ya, aunque el botón todavía no exista.

Ninguna otra duda abierta pendiente.
